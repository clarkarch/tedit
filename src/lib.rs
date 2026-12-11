//! tedit: a terminal text editor built on `OpenTUI`.

use opentui::prelude::*;

/// Starts the editor and blocks until the user quits.
///
/// # Errors
///
/// Returns an error when the terminal cannot be set up or a frame fails to draw.
pub fn run() -> Result<()> {
    let app = App::new(AppOptions { title: Some("tedit".into()), ..AppOptions::default() })?;
    let theme = app.theme();

    let editor = Textarea::new(&app).set_keymap(Textarea::gui_keymap()).placeholder("Start typing...").grow(1.0);
    let frame = View::new(&app)
        .column()
        .grow(1.0)
        .border(BorderStyle::Rounded)
        .border_color(theme.accent)
        .title(" untitled ")
        .padding_x(1)
        .child(&editor);
    let hints = Text::new(&app, " Ctrl+Q quit ").fg(theme.muted).bg(theme.highlight_bg);
    let layout = View::new(&app).column().grow(1.0).child(&frame).child(&hints);

    app.root().add(&layout);
    app.focus(&editor);
    app.on_key(move |cx, key| {
        if is_quit(key) {
            cx.quit();
        }
    });

    app.run()
}

/// Whether `key` is the global quit shortcut.
#[must_use]
pub fn is_quit(key: &KeyEvent) -> bool {
    key.matches("ctrl+q")
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn ctrl_q_quits() {
        assert!(is_quit(&KeyEvent::new(KeyCode::Char('q'), Modifiers::CTRL)));
    }

    #[test]
    fn plain_q_keeps_typing() {
        assert!(!is_quit(&KeyEvent::new(KeyCode::Char('q'), Modifiers::NONE)));
    }
}
