// Provide drag feedback while Phoenix retains ownership of file upload handling.
export const ResumeDrop = {
  // Register named listeners so nested children cannot flicker or retain the highlight.
  mounted() {
    this.depth = 0
    this.applyDroppedFile = false
    // Only advertise a drop when the actual upload input can accept it.
    this.canDrop = event => !this.el.querySelector('input[type="file"]').disabled &&
      Array.from(event.dataTransfer?.types || []).includes("Files")
    // Clear transient feedback after a drop, cancellation or window focus loss.
    this.reset = () => {
      this.depth = 0
      this.el.classList.remove("resume-drag-over")
    }
    // Count nested enters so moving across labels or buttons keeps feedback steady.
    this.enter = event => {
      if (!this.canDrop(event)) return
      event.preventDefault()
      this.depth += 1
      this.el.classList.add("resume-drag-over")
    }
    // Advertise a copy action without intercepting Phoenix's drop handler.
    this.over = event => {
      if (!this.canDrop(event)) return
      event.preventDefault()
      event.dataTransfer.dropEffect = "copy"
    }
    // Remove feedback only after leaving the entire drop zone.
    this.leave = () => {
      this.depth = Math.max(0, this.depth - 1)
      if (this.depth === 0) this.reset()
    }
    // Mark only file drops; native picker input events continue to require Apply.
    this.drop = event => {
      this.applyDroppedFile = this.canDrop(event) && event.dataTransfer.files.length === 1
    }
    // Include the drop intent in Phoenix's change event; never race it with submit.
    this.input = event => {
      if (event.target.type !== "file") return
      this.el.querySelector('[name="resume[auto_apply]"]').value = String(this.applyDroppedFile)
      this.applyDroppedFile = false
    }
    this.el.addEventListener("drop", this.drop, true)
    this.el.addEventListener("input", this.input)
    this.el.addEventListener("dragenter", this.enter)
    this.el.addEventListener("dragover", this.over)
    this.el.addEventListener("dragleave", this.leave)
    window.addEventListener("drop", this.reset, true)
    window.addEventListener("dragend", this.reset)
    window.addEventListener("blur", this.reset)
  },
  // LiveView patches must not leave a busy upload looking receptive to files.
  updated() {
    if (this.el.querySelector('input[type="file"]').disabled) this.reset()
  },
  // Release all listeners when navigating away from onboarding.
  destroyed() {
    this.el.removeEventListener("drop", this.drop, true)
    this.el.removeEventListener("input", this.input)
    this.el.removeEventListener("dragenter", this.enter)
    this.el.removeEventListener("dragover", this.over)
    this.el.removeEventListener("dragleave", this.leave)
    window.removeEventListener("drop", this.reset, true)
    window.removeEventListener("dragend", this.reset)
    window.removeEventListener("blur", this.reset)
  },
}
