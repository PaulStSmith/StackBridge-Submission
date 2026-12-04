import test from "node:test"
import assert from "node:assert/strict"
import {AvatarCropper} from "../../assets/js/avatar_cropper.js"

// Tiny event-target double tests the hook boundary without a browser or image upload.
function target() {
  return {
    handlers: {}, files: [], value: "", hidden: true, textContent: "",
    // Record listeners so tests can exercise the same entry points as picker/drop events.
    addEventListener(name, callback) { this.handlers[name] = callback },
    // Styling is irrelevant to routing files through validation.
    classList: {add() {}, remove() {}},
  }
}

// Verify dropped files cannot navigate the page and both entry points share validation.
test("drop and picker route one file through the same loader", () => {
  const nodes = new Map()
  const hook = {...AvatarCropper, el: {
    // Supply a stable element for each selector used by the hook.
    querySelector(selector) {
      if (!nodes.has(selector)) nodes.set(selector, target())
      return nodes.get(selector)
    },
  }}
  hook.mounted()
  const loaded = []
  // Capture file routing instead of decoding an image in this event-boundary test.
  hook.loadFile = file => loaded.push(file)
  const file = {type: "image/png", size: 123}
  let prevented = false
  nodes.get("[data-drop-zone]").handlers.drop({
    dataTransfer: {files: [file]},
    // A handled file drop must cancel the browser's default navigation/upload behavior.
    preventDefault() { prevented = true },
    stopPropagation() {},
  })
  assert.equal(prevented, true)
  assert.deepEqual(loaded, [file])
  nodes.get("input[type=file]").files = [file]
  nodes.get("input[type=file]").handlers.change()
  assert.deepEqual(loaded, [file, file])
  nodes.get("[data-drop-zone]").handlers.drop({
    dataTransfer: {files: [file, file]}, preventDefault() {}, stopPropagation() {},
  })
  assert.equal(loaded.length, 2)
  assert.match(hook.status.textContent, /one image/)
})

// Validate source limits before the browser decodes any unsupported or oversized photo.
test("invalid sources are rejected before decoding and pending reads cannot win after cancel", async () => {
  const original = globalThis.createImageBitmap
  let decoded = 0
  let finish
  // Delay one synthetic decode to exercise cancellation without timing sleeps.
  globalThis.createImageBitmap = () => { decoded++; return new Promise(resolve => { finish = resolve }) }
  const hook = {...AvatarCropper, revision: 0, controls: {hidden: true}, status: {}, file: {value: ""}}
  try {
    await hook.loadFile({type: "text/html", size: 10})
    await hook.loadFile({type: "image/png", size: 6 * 1024 * 1024})
    assert.equal(decoded, 0)
    const pending = hook.loadFile({type: "image/png", size: 10})
    hook.reset()
    let closed = false
    // An obsolete bitmap is released instead of replacing the cancelled preview.
    finish({width: 256, height: 256, close() { closed = true }})
    await pending
    assert.equal(closed, true)
    assert.equal(hook.image, null)
    assert.equal(hook.controls.hidden, true)
  } finally { globalThis.createImageBitmap = original }
})
