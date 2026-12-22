"""Read-only TestFlight access check. Only print fixed labels, states and booleans."""
import base64
import http.client
import json
import os
import re
import time
from urllib.parse import urlencode

from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import ec, utils


def segment(value):
    if not isinstance(value, bytes):
        value = json.dumps(value, separators=(",", ":")).encode()
    return base64.urlsafe_b64encode(value).rstrip(b"=").decode()


def token():
    now = int(time.time())
    header = segment(dict(alg="ES256", kid=os.environ["ASC_KEY_ID"], typ="JWT"))
    claims = segment(dict(iss=os.environ["ASC_ISSUER_ID"], iat=now, exp=now+180, aud="appstoreconnect-v1"))
    message = header + "." + claims
    key = serialization.load_pem_private_key(base64.b64decode(os.environ["ASC_KEY_BASE64"]), None)
    signature = key.sign(message.encode(), ec.ECDSA(hashes.SHA256()))
    r, s = utils.decode_dss_signature(signature)
    return message + "." + segment(r.to_bytes(32, "big") + s.to_bytes(32, "big"))


def get(path, **query):
    conn = http.client.HTTPSConnection("api.appstoreconnect.apple.com", timeout=20)
    try:
        endpoint = "/v1/" + path + ("?" + urlencode(query) if query else "")
        conn.request("GET", endpoint, headers={"Authorization": "Bearer " + token()})
        response = conn.getresponse()
        if response.status != 200:
            raise SystemExit(f"Apple HTTP {response.status} reading {path.split('/')[-1]}")
        return json.load(response)
    finally:
        conn.close()


def group_key(name):
    return re.sub("[^a-z]", "", name.lower()).replace("and", "")


def inspect(build_number):
    if not re.fullmatch(r"[0-9]{1,12}(?:[.][0-9]{1,6}){0,2}", build_number):
        raise SystemExit("Expected a numeric build number")
    apps = get("apps", **{"filter[bundleId]": "com.cjaratech.anomalyai"})["data"]
    if len(apps) != 1:
        raise SystemExit("No unique app match")
    app = apps[0]["id"]
    groups = get("betaGroups", **{"filter[app]": app, "limit": 200})["data"]
    external = [g for g in groups if g["attributes"]["isInternalGroup"] is False]
    family = [g for g in external if group_key(g["attributes"]["name"]) in ("friendsfamily", "familyfriends")]
    print("CHECK external group count", len(external), "family matches", len(family))
    builds = get("builds", **{"filter[app]": app, "filter[version]": build_number,
                             "include": "preReleaseVersion,buildBetaDetail"})
    if len(builds["data"]) != 1:
        raise SystemExit("No unique build yet")
    build = builds["data"][0]
    info = {row["type"]: row["attributes"] for row in builds.get("included", [])}
    beta = info.get("buildBetaDetails", {})
    version = info.get("preReleaseVersions", {}).get("version")
    print("CHECK build", version, build_number, build["attributes"]["processingState"],
          "expired", build["attributes"]["expired"])
    print("CHECK external", beta.get("externalBuildState"), "internal", beta.get("internalBuildState"),
          "auto notify", beta.get("autoNotifyEnabled"))
    if len(family) == 1:
        group = family[0]
        linked = get("betaGroups/" + group["id"] + "/relationships/builds", limit=200)["data"]
        print("CHECK family assigned", any(row["id"] == build["id"] for row in linked),
              "public link enabled", group["attributes"].get("publicLinkEnabled", False))
        testers = get("betaGroups/" + group["id"] + "/relationships/betaTesters", limit=1)
        print("CHECK family has testers", bool(testers["data"]))


if __name__ == "__main__":
    inspect(os.environ["BUILD_NUMBER"])
