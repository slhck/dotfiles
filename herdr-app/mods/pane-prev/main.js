// Opened by a key as an invisible popup: focuses the prev pane in the
// current tab (wrapping around), then closes itself.
import { View, div } from "gpui-kit";
import { closeOverlay, focused, panes, props, run } from "herdr";

export default class PanePrev extends View {
  init() {
    const tab = focused()?.tab;
    const list = tab ? panes().filter((p) => p.tab === tab) : [];
    if (list.length > 1) {
      const i = list.findIndex((p) => p.focused);
      run("pane.focus", { pane: list[(i + -1 + list.length) % list.length].pane });
    }
    const overlay = props()?.overlay;
    if (overlay) closeOverlay(overlay);
  }

  render() {
    return div();
  }
}
