import { createServer } from "node:http";
import { connect } from "node:http2";
import { sign } from "node:crypto";
import { readFileSync, writeFileSync, existsSync } from "node:fs";

const { PORT = 3000, APNS_KEY_PATH, APNS_KEY_ID, APNS_TEAM_ID, APNS_BUNDLE_ID, APNS_ENV } = process.env;
const host = APNS_ENV === "production" ? "https://api.push.apple.com" : "https://api.sandbox.push.apple.com";
const tokens = existsSync("tokens.json") ? JSON.parse(readFileSync("tokens.json")) : {};

let jwt = { iat: 0 };
function bearer() {
  const iat = Math.floor(Date.now() / 1000);
  if (iat - jwt.iat > 3000) {
    const b64 = (o) => Buffer.from(JSON.stringify(o)).toString("base64url");
    const body = `${b64({ alg: "ES256", kid: APNS_KEY_ID })}.${b64({ iss: APNS_TEAM_ID, iat })}`;
    const sig = sign("sha256", Buffer.from(body), { key: readFileSync(APNS_KEY_PATH), dsaEncoding: "ieee-p1363" });
    jwt = { iat, token: `${body}.${sig.toString("base64url")}` };
  }
  return jwt.token;
}

function push(token, aps) {
  return new Promise((resolve, reject) => {
    const client = connect(host);
    const req = client.request({
      ":method": "POST",
      ":path": `/3/device/${token}`,
      authorization: `bearer ${bearer()}`,
      "apns-push-type": "liveactivity",
      "apns-topic": `${APNS_BUNDLE_ID}.push-type.liveactivity`,
      "apns-priority": "10",
    });
    let status, body = "";
    req.on("response", (h) => (status = h[":status"]));
    req.on("data", (d) => (body += d));
    req.on("end", () => (client.close(), status === 200 ? resolve({ ok: true }) : reject(new Error(`${status} ${body}`))));
    req.on("error", reject);
    req.end(JSON.stringify({ aps: { timestamp: Math.floor(Date.now() / 1000), ...aps } }));
  });
}

const routes = {
  "/register/push-to-start": ({ token }) => (tokens.pushToStart = token),
  "/register/activity": ({ orderId, token }) => (tokens[orderId] = token),
  "/activity/start": ({ orderId, state }) =>
    push(tokens.pushToStart, {
      event: "start",
      "attributes-type": "DeliveryAttributes",
      attributes: { orderId },
      "content-state": state,
      alert: { title: "Order", body: state.status },
    }),
  "/activity/update": ({ orderId, state }) => push(tokens[orderId], { event: "update", "content-state": state }),
  "/activity/end": ({ orderId, state }) => push(tokens[orderId], { event: "end", "content-state": state }),
};

createServer(async (req, res) => {
  try {
    let raw = "";
    for await (const chunk of req) raw += chunk;
    const result = await routes[req.url](JSON.parse(raw));
    writeFileSync("tokens.json", JSON.stringify(tokens));
    console.log(req.url, raw);
    res.end(JSON.stringify(result ?? { ok: true }));
  } catch (e) {
    console.error(req.url, e.message);
    res.writeHead(500).end(e.message);
  }
}).listen(PORT);
