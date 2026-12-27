set shell := ["bash", "-eu", "-o", "pipefail", "-c"]
export GODOT := env("GODOT", "godot")

default:
    just --list

# Set up Git LFS when available and import the project
setup:
    if [[ -e .git ]] && command -v git-lfs >/dev/null; then git lfs install --local; fi
    just import

# Prepare the Godot extension cache
prepare:
    mkdir -p godot/.godot
    test -f godot/.godot/extension_list.cfg || printf '%s\n' 'res://game.gdextension' > godot/.godot/extension_list.cfg

# Compile the Rust extension
build:
    cargo build --locked --manifest-path rust/Cargo.toml

# Import Godot resources
import: build prepare
    "$GODOT" --headless --path godot --import

# Open the Godot editor
editor: build prepare
    "$GODOT" --editor --path godot

# Launch the game or a specific scene
run scene="": build prepare
    "$GODOT" --path godot {{ if scene == "" { "" } else { quote(scene) } }}

# Automatically recompile on changes
watch:
    watchexec -w rust/src -w rust/Cargo.toml -- just build

# Format Rust source
fmt:
    cargo fmt --manifest-path rust/Cargo.toml

# Check formatting and linting
check:
    cargo fmt --manifest-path rust/Cargo.toml --check
    cargo clippy --locked --manifest-path rust/Cargo.toml --all-targets -- -D warnings

# Run unit tests
test:
    cargo test --locked --manifest-path rust/Cargo.toml

# Validate game initialization
smoke: import
    mkdir -p build
    "$GODOT" --headless --path godot --quit-after 60 2>&1 | tee build/smoke.log
    grep -Fq "Game initialized successfully!" build/smoke.log
    ! grep -E '^(SCRIPT )?ERROR:' build/smoke.log

# Run all validation checks
verify: check test smoke

# Compile an optimized Rust extension
release:
    cargo build --release --locked --manifest-path rust/Cargo.toml

# Download Git LFS assets
lfs-pull:
    git lfs pull

# Clean Rust compilation artifacts
clean:
    cargo clean --manifest-path rust/Cargo.toml

# Check required tools and report optional ones
doctor:
    @echo "Required tools (Bash $BASH_VERSION)"
    "$GODOT" --version
    rustc --version
    cargo --version
    cargo fmt --version
    cargo clippy --version
    git --version
    just --version
    @echo "Optional tools"
    @if command -v git-lfs >/dev/null; then git lfs version; else echo "Git LFS is not installed"; fi
    @if command -v watchexec >/dev/null; then watchexec --version; else echo "Watchexec is not installed"; fi

# Capture game logs
run-log: build prepare
    mkdir -p build
    "$GODOT" --path godot 2>&1 | tee build/game.log

# Generate local Rust documentation
docs:
    cargo doc --manifest-path rust/Cargo.toml --open
