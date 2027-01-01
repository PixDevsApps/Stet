//! The language definitions Stet carries for languages GtkSourceView has none for, compiled
//! into the binary as a GResource (`app/resources/`).

use gtk4::gio;

/// The resource folder with the `.lang` files, as GtkSourceView's search path names it.
const BUNDLED_SPECS: &str = "resource:///io/github/pixdevsapps/Stet/language-specs/";

/// Adds the bundled definitions to GtkSourceView's languages. Call once at startup, before
/// anything asks for a language: the manager reads its search path only once. They go last, so
/// a definition in the user's `gtksourceview-5/language-specs`, or one GtkSourceView gains
/// later, wins over ours.
pub fn install() {
    gio::resources_register_include!("stet.gresource").expect("the built-in resources are valid");
    sourceview5::LanguageManager::default().append_search_path(BUNDLED_SPECS);
}
