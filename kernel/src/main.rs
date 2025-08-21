#![no_std]
#![no_main]

#![feature(custom_test_frameworks)]
#![test_runner(crate::test_runner)]
#![reexport_test_harness_main = "test_main"]

static HELLO: &[u8] = b"Hello, world!";

#[unsafe(no_mangle)]
pub extern "C" fn kmain() {
    let vga = 0xb8000 as *mut u8;
    for (i, &b) in HELLO.iter().enumerate() {
        unsafe {
            *vga.offset(i as isize * 2) = b;
            *vga.offset(i as isize * 2 + 1) = 0x07; // light gray on black
        }
    }

    #[cfg(test)]
    test_main();

    loop {}
}

#[panic_handler]
fn panic(_info: &core::panic::PanicInfo) -> ! {
    loop {}
}

#[cfg(test)]
fn test_runner(tests: &[&dyn Fn()]) {
    for test in tests {
        test();
    }
}
