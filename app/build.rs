//! Compiles the GResource bundle Stet carries: the language definitions GtkSourceView lacks.

use std::env;
use std::path::PathBuf;
use std::process::Command;

fn main() {
    println!("cargo::rerun-if-changed=resources");
    let target =
        PathBuf::from(env::var_os("OUT_DIR").expect("cargo sets OUT_DIR")).join("stet.gresource");
    let status = Command::new("glib-compile-resources")
        .arg("--sourcedir=resources")
        .arg(format!("--target={}", target.display()))
        .arg("resources/stet.gresource.xml")
        .status()
        .expect("glib-compile-resources runs (part of GLib's development tools)");
    assert!(status.success(), "glib-compile-resources failed: {status}");
}
