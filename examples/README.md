# Megido HTTP API examples

The steps of the [HTTP API quickstart](https://megido.io/docs/api/quickstart?utm_source=github-examples&utm_medium=referral) as scripts, in curl, Python and JavaScript. Each script runs three steps:

1. **Without a key**, within a free quota of your network each calendar month: `usage`, then `search_cohorts` for the niches of a topic. Past the quota the API refuses with a message that a key is the way on; with `MEGIDO_API_KEY` set the step is left out.
2. **A key through a link**, with `--get-key` when `MEGIDO_API_KEY` is not set: the script prints a link and a code for your user, who signs in or continues without registration and allows the key; then it prints the key, once.
3. **With the key**, from `MEGIDO_API_KEY` or the step before: `usage`, then the estimate of a `search_projects` call. An estimate is free: the scripts run nothing that charges.

| Language | Needs | Run |
|---|---|---|
| curl | curl and a POSIX shell | `sh quickstart.sh` or `sh quickstart.sh --get-key` |
| Python | Python 3.9 or later and `requests` | `pip install requests`, then `python quickstart.py` or `python quickstart.py --get-key` |
| JavaScript | Node 18 or later | `node quickstart.mjs` or `node quickstart.mjs --get-key` |

Keep the key on your server: the API takes no calls from web pages. A registered account also creates keys in the [Megido portal](https://portal.megido.io/login?utm_source=github-examples&utm_medium=referral), under Keys and apps.

Wherever you quote or show data from the API, give a link to https://megido.io. Every tool's arguments, answers and errors are in the [API reference](https://megido.io/docs/api?utm_source=github-examples&utm_medium=referral); the same calls are in the [Postman collection](https://www.postman.com/megido-io/megido-http-api).
