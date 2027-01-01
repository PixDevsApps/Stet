mod actions;
mod activation;
mod application;
mod cli;
mod config;
mod convert;
mod editor;
mod languages;
mod logging;
mod monitor;
mod preferences;
mod runtime;
#[cfg(feature = "selftest")]
mod selftest;
#[expect(
    unsafe_code,
    reason = "safe wrappers over the GTK and GtkSourceView C calls the bindings lack"
)]
mod sys;
mod theme;
mod window;

use gtk4::glib::ExitCode;
use std::time::Instant;

fn main() -> ExitCode {
    let started = Instant::now();
    if let Err(error) = logging::init() {
        eprintln!("Could not initialize logging: {error}");
        return ExitCode::FAILURE;
    }
    // Parsed here first, so a typo never reaches a running editor (ADR-011).
    let parsed = match cli::parse(std::env::args_os()) {
        Ok(parsed) => parsed,
        Err(error) => {
            let _ = error.print();
            return u8::try_from(error.exit_code()).map_or(ExitCode::FAILURE, ExitCode::from);
        }
    };
    let exit_after = match config::exit_after_from_env() {
        Ok(exit_after) => exit_after,
        Err(message) => {
            tracing::error!("{message}");
            return ExitCode::FAILURE;
        }
    };
    #[cfg(feature = "selftest")]
    if let Some(script) = parsed.self_test {
        return selftest::run(&script, started);
    }
    let config = config::AppConfig::from_env(exit_after);
    // A command line goes to a running Stet, started through D-Bus if need be, so that
    // `--wait` waits for its own tabs only (ADR-011). The service itself skips this.
    if !parsed.service {
        let outcome = activation::prepare(&config.app_id, parsed.wait);
        tracing::debug!(?outcome, "command line");
    }
    application::run(config, started)
}
