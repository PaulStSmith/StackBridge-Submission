// Decode and crop locally: the server receives only a 256px PNG, never the source file.
export const AvatarCropper = {
  // Register bounded file loading and accessible position/zoom controls once per mount.
  mounted() {
    this.controls = this.el.querySelector("[data-crop-controls]")
    this.canvas = this.el.querySelector("canvas")
    this.status = this.el.querySelector("[data-crop-status]")
    this.file = this.el.querySelector("input[type=file]")
    this.sliders = ["zoom", "x", "y"].map(key => this.el.querySelector(`[data-${key}]`))
    this.revision = 0
    // Each input redraws the same square viewport; CSS supplies the circular preview mask.
    this.sliders.forEach(input => input.addEventListener("input", () => this.draw()))
    // A generation counter prevents a slow earlier decode from replacing the latest selection.
    this.file.addEventListener("change", async () => {
      const revision = ++this.revision
      this.image?.close()
      this.image = null
      this.controls.hidden = true
      const file = this.file.files[0]
      if (!file) return
      if (!['image/png', 'image/jpeg', 'image/webp'].includes(file.type) || file.size > 5 * 1024 * 1024) {
        this.status.textContent = "Choose a PNG, JPEG or WebP image up to 5 MB."
        return
      }
      try {
        const image = await createImageBitmap(file)
        if (revision !== this.revision) { image.close(); return }
        if (image.width * image.height > 16000000) {
          image.close()
          this.status.textContent = "Choose an image up to 16 megapixels."
          return
        }
        this.image = image
        this.sliders.forEach((slider, index) => { slider.value = index === 0 ? 1 : 0.5 })
        this.controls.hidden = false
        this.status.textContent = "Adjust the circle with zoom and position, then save."
        this.draw()
      } catch {
        if (revision === this.revision) this.status.textContent = "That image could not be opened. Choose another file."
      }
    })
    // Encoding through canvas omits source EXIF and other original file metadata.
    this.el.querySelector("[data-save]").addEventListener("click", () => {
      if (!this.image) return
      this.pushEvent("save_crop", {avatar_data: this.canvas.toDataURL("image/png")})
      this.reset()
      this.status.textContent = "Crop submitted. Check the save notification above."
    })
    // Cancel discards the local image without touching the saved profile.
    this.el.querySelector("[data-cancel]").addEventListener("click", () => this.reset())
  },

  // Cover the viewport at every zoom, clamping offsets so empty edges cannot appear.
  draw() {
    if (!this.image) return
    const [zoom, x, y] = this.sliders.map(input => Number(input.value))
    const size = Math.min(this.image.width, this.image.height) / zoom
    const context = this.canvas.getContext("2d")
    context.clearRect(0, 0, 256, 256)
    context.drawImage(this.image, (this.image.width - size) * x, (this.image.height - size) * y, size, size, 0, 0, 256, 256)
  },

  // Release decoded image memory and invalidate outstanding asynchronous file reads.
  reset() {
    ++this.revision
    this.image?.close()
    this.image = null
    this.file.value = ""
    this.controls.hidden = true
    this.status.textContent = ""
  },

  // Live navigation must not leave a decoded personal photo retained by this hook.
  destroyed() { this.reset() },
}
