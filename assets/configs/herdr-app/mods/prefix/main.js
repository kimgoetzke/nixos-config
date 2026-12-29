import { View, div } from "gpui-kit";
import { h_flex, v_flex } from "gpui-base";
import { closeOverlay, props, run, theme } from "herdr";

const actions = {
  t: "space.new",
  w: "space.close",
  r: "space.rename",
  z: "pane.zoom",
  "alt-t": "tab.new",
  "alt-w": "tab.close",
  "alt-r": "tab.rename",
  "ctrl-n": "agent.next",
};

export default class Prefix extends View {
  init(_, cx) {
    this.handle = cx.focus_handle();
    this.handle.focus();
  }

  render() {
    const t = theme();
    const row = (label, hints) => h_flex()
      .child(div().w(100).text_color(t.accent).font_semibold().child(label))
      .child(div().child(hints));

    return v_flex().id("prefix").track_focus(this.handle)
      .on_key_down(({ keystroke }, cx) => {
        cx.stop_propagation();
        closeOverlay(props().overlay);
        if (keystroke === "f") return run("mod.open", { name: "picker" });
        const digit = /^(alt-|ctrl-)?([1-9])$/.exec(keystroke);
        if (digit) {
          const target = digit[1] === "alt-" ? "tab" : digit[1] === "ctrl-" ? "agent" : "space";
          return run(target + ".select", { index: Number(digit[2]) });
        }
        if (actions[keystroke]) run(actions[keystroke]);
      })
      .size_full().bg(t.popover).text_color(t.foreground).text_size(13).p(14).gap(6)
      .child(row("Space", "t new   w close   r rename   1–9 select"))
      .child(row("Tab · Alt", "t new   w close   r rename   1–9 select"))
      .child(row("Agent · Ctrl", "n next   1–9 select"))
      .child(row("Other", "f picker   z zoom pane   Esc cancel"));
  }
}
