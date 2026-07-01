import assert from "node:assert/strict";
import { spawn } from "node:child_process";
import { createServer } from "node:http";
import { after, before, test } from "node:test";

const mockPort = 18642;
const appPort = 14173;
let mockServer;
let appProcess;
let receivedRequest;

before(async () => {
  mockServer = createServer((request, response) => {
    if (request.url === "/health") {
      response.writeHead(200, { "Content-Type": "application/json" });
      response.end('{"status":"ok"}');
      return;
    }

    if (request.url === "/v1/chat/completions" && request.method === "POST") {
      let raw = "";
      request.setEncoding("utf8");
      request.on("data", (chunk) => { raw += chunk; });
      request.on("end", () => {
        receivedRequest = {
          authorization: request.headers.authorization,
          sessionKey: request.headers["x-hermes-session-key"],
          body: JSON.parse(raw)
        };
        response.writeHead(200, { "Content-Type": "application/json" });
        response.end(JSON.stringify({
          model: "hermes-agent",
          choices: [{ message: { role: "assistant", content: "来自测试 Hermes 的回复" } }]
        }));
      });
      return;
    }

    response.writeHead(404);
    response.end();
  });

  await new Promise((resolve) => mockServer.listen(mockPort, "127.0.0.1", resolve));

  appProcess = spawn(process.execPath, ["server.mjs"], {
    cwd: process.cwd(),
    env: {
      ...process.env,
      PORT: String(appPort),
      HERMES_BASE_URL: `http://127.0.0.1:${mockPort}/v1`,
      HERMES_API_KEY: "test-secret",
      HERMES_SESSION_KEY: "dijiu-test-player"
    },
    stdio: "ignore"
  });

  await waitForServer(`http://127.0.0.1:${appPort}/api/hermes/status`);
});

after(async () => {
  appProcess?.kill();
  await new Promise((resolve) => mockServer?.close(resolve));
});

test("reports Hermes connection status", async () => {
  const response = await fetch(`http://127.0.0.1:${appPort}/api/hermes/status`);
  const payload = await response.json();
  assert.equal(response.status, 200);
  assert.deepEqual(payload, {
    configured: true,
    connected: true,
    model: "hermes-agent"
  });
});

test("proxies chat without exposing the API key to the client response", async () => {
  const response = await fetch(`http://127.0.0.1:${appPort}/api/hermes/chat`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      messages: [
        { role: "system", content: "伙伴规则" },
        { role: "user", content: "今天练什么？" }
      ]
    })
  });
  const payload = await response.json();

  assert.equal(response.status, 200);
  assert.equal(payload.content, "来自测试 Hermes 的回复");
  assert.equal(receivedRequest.authorization, "Bearer test-secret");
  assert.equal(receivedRequest.sessionKey, "dijiu-test-player");
  assert.equal(receivedRequest.body.stream, false);
  assert.match(receivedRequest.body.messages[0].content, /cannot judge task completion/);
  assert.match(receivedRequest.body.messages[0].content, /伙伴规则/);
  assert.equal(JSON.stringify(payload).includes("test-secret"), false);
});

async function waitForServer(url) {
  for (let attempt = 0; attempt < 40; attempt += 1) {
    try {
      const response = await fetch(url);
      if (response.ok) return;
    } catch {
      // The child process may still be starting.
    }
    await new Promise((resolve) => setTimeout(resolve, 50));
  }
  throw new Error("App server did not start");
}
