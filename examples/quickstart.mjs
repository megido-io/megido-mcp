// The Megido HTTP API quickstart in JavaScript: calls without a key, a key through a link,
// calls with it. Node 18 or later, no packages.
//
// Run:
//   node quickstart.mjs             # calls without a key; with MEGIDO_API_KEY set, calls with it too
//   node quickstart.mjs --get-key   # also asks your user for a key through a link
//
// The steps are explained at https://megido.io/docs/api/quickstart?utm_source=github-examples&utm_medium=referral

const API = process.env.MEGIDO_API_URL ?? "https://api.megido.io/v1";

async function post(path, body, key) {
  const response = await fetch(`${API}${path}`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      ...(key && { Authorization: `Bearer ${key}` }),
    },
    body: JSON.stringify(body ?? {}),
  });
  return { ok: response.ok, body: await response.json() };
}

/** Calls a tool and returns its answer: summary, data and meta. */
async function call(tool, body, key) {
  const answer = await post(`/tools/${tool}`, body, key);
  if (!answer.ok) {
    const { code, message } = answer.body.error;
    throw new Error(`${tool}: ${code}: ${message}`);
  }
  return answer.body;
}

/** Asks your user for a key: prints a link and a code, and waits until they allow it. */
async function getKey() {
  const { body: request } = await post("/keys/request", {
    client_name: "Megido quickstart example",
  });
  console.log(`Open ${request.link} and check that it shows the code ${request.code}.`);
  for (;;) {
    await new Promise((resolve) => setTimeout(resolve, request.interval * 1000));
    const answer = await post("/keys/token", { device_code: request.device_code });
    if (answer.ok) return answer.body.key;
    const { code, message } = answer.body.error;
    if (code !== "authorization_pending" && code !== "slow_down") throw new Error(message);
  }
}

let key = process.env.MEGIDO_API_KEY;

if (!key) {
  console.log("1. Without a key, within a free quota of your network");
  try {
    console.log((await call("usage")).summary);
    console.log(
      (await call("search_cohorts", { text: "invoicing for freelancers", limit: 3 })).summary,
    );
  } catch (refusal) {
    // Past the free quota of your network, a key is the way on.
    console.log(refusal.message);
  }
}

if (!key && process.argv.includes("--get-key")) {
  console.log("2. A key through a link");
  key = await getKey();
  console.log(`Your key, shown once: ${key}`);
  console.log("Keep it on your server, for example in MEGIDO_API_KEY.");
}

if (key) {
  console.log("3. With the key: an estimate, which is free; its quote_token would run the call");
  try {
    console.log((await call("usage", {}, key)).summary);
    const body = { text: "invoicing for freelancers", limit: 5, estimate: true };
    console.log((await call("search_projects", body, key)).summary);
  } catch (refusal) {
    console.error(refusal.message);
    process.exit(1);
  }
}
