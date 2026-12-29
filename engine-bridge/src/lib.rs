//! Native boundary between the SwiftUI launcher and the Horizon engine.
//!
//! This crate intentionally contains no copied Horizon implementation yet.
//! The upstream engine must first be audited for platform assumptions and
//! LGPL-3.0 compliance. Keep exported functions C-compatible.

use std::ffi::c_char;
use std::sync::atomic::{AtomicBool, Ordering};

static ENGINE_INITIALIZED: AtomicBool = AtomicBool::new(false);

/// ABI version lets Swift reject an incompatible native library.
#[no_mangle]
pub extern "C" fn horizon_bridge_abi_version() -> u32 {
    1
}

/// Initializes the bridge boundary. This does not start Minecraft yet.
#[no_mangle]
pub extern "C" fn horizon_bridge_initialize() -> bool {
    ENGINE_INITIALIZED.store(true, Ordering::SeqCst);
    true
}

/// Returns whether the bridge boundary was initialized.
#[no_mangle]
pub extern "C" fn horizon_bridge_is_initialized() -> bool {
    ENGINE_INITIALIZED.load(Ordering::SeqCst)
}

/// Stable human-readable status string owned by this static library.
#[no_mangle]
pub extern "C" fn horizon_bridge_status() -> *const c_char {
    static STATUS: &[u8] = b"bridge-ready;engine-not-linked\0";
    STATUS.as_ptr().cast()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn exposes_supported_abi_version() {
        assert_eq!(horizon_bridge_abi_version(), 1);
    }

    #[test]
    fn initializes_bridge_without_claiming_engine_is_running() {
        assert!(horizon_bridge_initialize());
        assert!(horizon_bridge_is_initialized());
        let status = unsafe { std::ffi::CStr::from_ptr(horizon_bridge_status()) };
        assert_eq!(status.to_str().unwrap(), "bridge-ready;engine-not-linked");
    }
}
