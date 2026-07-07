use winresource::WindowsResource;

fn main() {
    if Ok("windows") == std::env::var("CARGO_CFG_TARGET_OS").as_deref() {
        let mut res = WindowsResource::new();
        res.set("ProductName", "Mailman")
            .set("FileDescription", "Mailman")
            .set("OriginalFilename", "mailman.exe")
            .set("InternalName", "mailman")
            .set("CompanyName", "Antonio Fernando")
            .set("LegalCopyright", "Copyright (c) Antonio Fernando")
            .set_icon("assets/icon.ico");

        res.compile().unwrap();
    }
}
