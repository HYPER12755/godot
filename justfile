#!/usr/bin/env bash
# =============================================================================
# MoonDrive — Justfile for fast development
# =============================================================================

# --- Variables ---
CARGO := cargo
CARGO_FLAGS := --locked
NIGHTLY := cargo +nightly
MOLD := -C link-arg=-fuse-ld=mold
SCCACHE := export RUSTC_WRAPPER=sccache
CRANELIFT := -Z codegen-backend=cranelift
JOBS := $(shell nproc)

# --- Dev commands ---
dev-check:
	RUSTC_WRAPPER=sccache CARGO_BUILD_JOBS=16 cargo +nightly check -Z codegen-backend=cranelift -j 16

dev-build:
	RUSTC_WRAPPER=sccache CARGO_BUILD_JOBS=16 cargo +nightly build -Z codegen-backend=cranelift -j 16

dev-check:
	RUSTC_WRAPPER=sccache CARGO_BUILD_JOBS=16 cargo +nightly check -Z codegen-backend=cranelift -j 16

# Release build (optimized)
build-release:
	CARGO_BUILD_JOBS=16 RUSTFLAGS="-C link-arg=-fuse-ld=mold" cargo build --release --locked

# Quick check
check:
	cargo check --locked

# Full release build
build-release:
	CARGO_BUILD_JOBS=16 RUSTFLAGS="-C link-arg=-fuse-ld=mold" cargo build --release --locked

# Quick check
quick-check:
	cargo check --locked --workspace

# Clean
clean:
	cargo clean

# Format
fmt:
	cargo fmt --all

# Run tests
test:
	cargo test --locked

# Watch mode (bacon)
watch:
	bacon

.PHONY: dev-check dev-build dev-check build-release clean fmt test watch
