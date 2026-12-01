"""The Megido HTTP API quickstart in Python: calls without a key, a key through a link, calls with it.

Run:
    pip install requests
    python quickstart.py             # calls without a key; with MEGIDO_API_KEY set, calls with it too
    python quickstart.py --get-key   # also asks your user for a key through a link

The steps are explained at https://megido.io/docs/api/quickstart?utm_source=github-examples&utm_medium=referral
"""

import os
import sys
import time

import requests

API = os.environ.get("MEGIDO_API_URL", "https://api.megido.io/v1")


class Refused(Exception):
    """A call the API refused; its message says what to do."""


def call(tool, body=None, key=None):
    """Calls a tool and returns its answer: summary, data and meta."""
    headers = {"Authorization": f"Bearer {key}"} if key else {}
    answer = requests.post(f"{API}/tools/{tool}", headers=headers, json=body or {}, timeout=60)
    if not answer.ok:
        error = answer.json()["error"]
        raise Refused(f"{tool}: {error['code']}: {error['message']}")
    return answer.json()


def get_key():
    """Asks your user for a key: prints a link and a code, and waits until they allow it."""
    request = requests.post(
        f"{API}/keys/request", json={"client_name": "Megido quickstart example"}, timeout=60
    ).json()
    print(f"Open {request['link']} and check that it shows the code {request['code']}.")
    while True:
        time.sleep(request["interval"])
        answer = requests.post(
            f"{API}/keys/token", json={"device_code": request["device_code"]}, timeout=60
        )
        if answer.ok:
            return answer.json()["key"]
        error = answer.json()["error"]
        if error["code"] not in ("authorization_pending", "slow_down"):
            raise SystemExit(error["message"])


key = os.environ.get("MEGIDO_API_KEY")

if not key:
    print("1. Without a key, within a free quota of your network")
    try:
        print(call("usage")["summary"])
        print(call("search_cohorts", {"text": "invoicing for freelancers", "limit": 3})["summary"])
    except Refused as refusal:
        # Past the free quota of your network, a key is the way on.
        print(refusal)

if not key and "--get-key" in sys.argv:
    print("2. A key through a link")
    key = get_key()
    print(f"Your key, shown once: {key}")
    print("Keep it on your server, for example in MEGIDO_API_KEY.")

if key:
    print("3. With the key: an estimate, which is free; its quote_token would run the call")
    try:
        print(call("usage", key=key)["summary"])
        body = {"text": "invoicing for freelancers", "limit": 5, "estimate": True}
        print(call("search_projects", body, key=key)["summary"])
    except Refused as refusal:
        raise SystemExit(str(refusal))
