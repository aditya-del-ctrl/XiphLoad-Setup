const test = require("node:test");
const assert = require("node:assert/strict");
const vm = require("node:vm");
const fs = require("node:fs");
const path = require("node:path");
const source = fs.readFileSync(path.join(__dirname, "../browser_extension/service-worker.js"), "utf8");

function fixture({ enabled = true, pauseFails, cancelFails, response } = {}) {
  const actions = [];
  const requests = [];
  let onCreated;
  const unused = { addListener() {} };
  const chrome = {
    storage: { local: { get: async () => ({ enabled }) } },
    runtime: { onStartup: unused, onInstalled: unused, onMessage: unused },
    contextMenus: { onClicked: unused },
    action: { setBadgeBackgroundColor() {}, setBadgeText() {} },
    downloads: {
      onCreated: { addListener(fn) { onCreated = fn; } },
      async pause() { actions.push("pause"); if (pauseFails) throw Error(); },
      async cancel() { actions.push("cancel"); if (cancelFails) throw Error(); },
      async resume() { actions.push("resume"); },
      async erase() { actions.push("erase"); },
    },
  };
  async function fetch(url, opts) {
    const body = JSON.parse(opts.body);
    requests.push(body);
    if (response === "offline") throw Error();
    return { ok: true, json: async () => response || { status: "accepted", url: body.url } };
  }
  vm.runInNewContext(source, { chrome, fetch, URL, AbortSignal, setTimeout() {} });
  return { actions, requests, onCreated };
}

const item = { id: 12, state: "in_progress", url: "https://example.org/file", filename: "C:\\Users\\test\\file.zip" };

test("only an accepted request cancels the browser download", async () => {
  const f = fixture();
  await f.onCreated(item);
  assert.deepEqual(f.actions, ["pause", "cancel", "erase"]);
  assert.deepEqual(f.requests, [{ url: item.url, filename: "file.zip" }]);
});

test("offline, mismatched and malformed responses resume the browser download", async () => {
  for (const response of ["offline", { status: "accepted", url: "wrong" }, {}]) {
    const f = fixture({ response });
    await f.onCreated(item);
    assert.deepEqual(f.actions, ["pause", "resume"]);
  }
});

test("leave completed, private, paused, non-HTTP and disabled downloads alone", async () => {
  const f = fixture();
  for (const patch of [{ state: "complete" }, { incognito: true }, { paused: true }, { url: "blob:test" }]) {
    await f.onCreated({ ...item, ...patch });
  }
  assert.deepEqual(f.actions, []);
  const disabled = fixture({ enabled: false });
  await disabled.onCreated(item);
  assert.deepEqual(disabled.actions, []);
});

test("pause failure prevents duplicate sends, cancel failure attempts recovery", async () => {
  const f = fixture({ pauseFails: true });
  await f.onCreated(item);
  assert.equal(f.requests.length, 0);
  const g = fixture({ cancelFails: true });
  await g.onCreated(item);
  assert.deepEqual(g.actions, ["pause", "cancel", "resume"]);
});

function startupFixture({ show = true, handled = false, windows = [{id: 4, focused: true}], failOnce = false } = {}) {
  let start;
  const calls = [];
  const unused = { addListener() {} };
  const chrome = {
    runtime: { onStartup: { addListener(fn) { start = fn; } }, onInstalled: unused, onMessage: unused },
    storage: {
      local: { get: async () => ({ showOnStartup: show }) },
      session: { get: async () => ({ startupHandled: handled }), set: async () => {} },
    },
    windows: { getAll: async () => windows },
    contextMenus: { onClicked: unused },
    downloads: { onCreated: unused },
    action: { async openPopup({windowId}) {
      calls.push(windowId);
      if (failOnce && calls.length === 1) throw Error("toolbar not ready");
    } },
  };
  vm.runInNewContext(source, { chrome, setTimeout(fn) { fn(); } });
  return { start, calls };
}

test("opens one popup when the profile starts and retries a busy toolbar", async () => {
  const normal = startupFixture();
  await normal.start();
  await normal.start();
  assert.deepEqual(normal.calls, [4]);
  const busy = startupFixture({failOnce: true});
  await busy.start();
  assert.deepEqual(busy.calls, [4, 4]);
});

test("respects opt-out, background startup, private and minimized windows", async () => {
  for (const args of [{handled:true}, {show:false}, {windows:[]}, {windows:[{focused:false}]},
      {windows:[{focused:true,incognito:true}]}, {windows:[{focused:true,state:"minimized"}]}]) {
    const f = startupFixture(args);
    await f.start();
    assert.deepEqual(f.calls, []);
  }
});

test("extension install events do not reset a saved startup preference", async () => {
  const store = { enabled: true, showOnStartup: false };
  let install;
  const unused = { addListener() {} };
  const chrome = {
    runtime: { onStartup: unused, onInstalled: {addListener(fn) { install = fn; }}, onMessage: unused },
    storage: {
      local: { get: async () => store, set: async changes => Object.assign(store, changes) },
      session: { get: async () => ({startupHandled: true}) },
    },
    contextMenus: { onClicked: unused, removeAll() {} },
    downloads: { onCreated: unused },
  };
  vm.runInNewContext(source, { chrome, setTimeout() {} });
  await install({ reason: "install" });
  await install({ reason: "update" });
  assert.equal(store.showOnStartup, false);
});
