import { spawn } from "node:child_process";
import { once } from "node:events";
import { readFile, rm, writeFile } from "node:fs/promises";
import net from "node:net";

const storageUrl = new URL("../impatiens.cirru", import.meta.url);
const serverOutput = [];

async function reservePort() {
  return await new Promise((resolve, reject) => {
    const srv = net.createServer();
    srv.unref();
    srv.on("error", reject);
    srv.listen(0, "127.0.0.1", () => {
      const address = srv.address();
      const port = typeof address === "object" && address ? address.port : 0;
      srv.close((err) => (err ? reject(err) : resolve(port)));
    });
  });
}

let hadStorage = false;
let originalStorage = null;
try {
  originalStorage = await readFile(storageUrl);
  hadStorage = true;
} catch (error) {
  if (error?.code !== "ENOENT") throw error;
}

const port = await reservePort();
const websocketUrl = `ws://127.0.0.1:${port}`;
const server = spawn("calcit", ["calcit.cirru", "--entry", "server"], {
  env: { ...process.env, port: String(port) },
});

for (const stream of [server.stdout, server.stderr]) {
  stream.on("data", (chunk) => serverOutput.push(chunk.toString()));
}

const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

function serverError(message) {
  const output = serverOutput.join("");
  return new Error(`${message}\n\nServer output:\n${output || "(no output)"}`);
}

async function waitForServerReady() {
  for (let attempt = 0; attempt < 40; attempt += 1) {
    if (server.exitCode !== null) {
      throw serverError("Native server exited before accepting WebSocket connections");
    }
    if (serverOutput.join("").includes("Server started on port:")) {
      await sleep(300);
      return;
    }
    await sleep(250);
  }
  throw serverError("Native server did not start within 10 seconds");
}

async function verifyWebSocketAuthFrame(wirePayload) {
  await new Promise((resolve, reject) => {
    const websocket = new WebSocket(websocketUrl);
    let sent = false;
    const timeout = setTimeout(
      () => reject(serverError(`WebSocket auth response timeout for ${JSON.stringify(wirePayload)}`)),
      10000,
    );

    websocket.addEventListener("open", () => {
      setTimeout(() => {
        sent = true;
        websocket.send(wirePayload);
      }, 300);
    });
    websocket.addEventListener("message", (event) => {
      const message = String(event.data);
      serverOutput.push(`WebSocket message: ${message}\n`);
      const loggedIn =
        message.includes(":logged-in? true") ||
        message.includes("[] :update :logged-in? ([] :replace true)");
      if (sent && loggedIn) {
        clearTimeout(timeout);
        websocket.close();
        resolve();
      }
    });
    websocket.addEventListener("error", (event) => {
      clearTimeout(timeout);
      reject(event.error || serverError("WebSocket connection failed"));
    });
  });
}

async function stopServer() {
  if (server.exitCode !== null) return;
  server.kill("SIGINT");
  await Promise.race([once(server, "exit"), sleep(3000)]);
  if (server.exitCode === null) server.kill("SIGKILL");
}

try {
  if (typeof WebSocket !== "function") {
    throw new Error("WebSocket is unavailable; run this smoke test with Node.js 22 or newer");
  }
  await waitForServerReady();
  const smokeUser = `smoke-${Date.now()}`;
  await verifyWebSocketAuthFrame(`\n[] :user/sign-up $ [] |${smokeUser} |smoke-pass\n`);
  await verifyWebSocketAuthFrame(`\n%:: 'Op 'user/log-in $ [] |${smokeUser} |smoke-pass\n`);
  await sleep(300);
  if (/\[Error\]|\nStack:\n/.test(serverOutput.join(""))) {
    throw serverError("Native server reported a runtime error after login");
  }
  if (server.exitCode !== null) throw serverError("Native server exited during smoke test");
} catch (error) {
  console.error(error instanceof Error ? error.message : error);
  process.exitCode = 1;
} finally {
  await stopServer();
  if (hadStorage) {
    await writeFile(storageUrl, originalStorage);
  } else {
    await rm(storageUrl, { force: true });
  }
}
