fn main() {
    println!("cargo::rerun-if-changed=linker.ld");
    println!("cargo:rustc-link-arg=--script=linker.ld");

    println!("cargo::rerun-if-changed=src/startup.S");
    cc::Build::new()
        .file("src/startup.S")
        .compile("startup");
}
