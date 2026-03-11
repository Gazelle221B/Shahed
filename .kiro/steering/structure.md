# Project Structure

## Source Code

```
src/
├── main.rs              # Bevy app entry point, plugin registration
├── material.rs          # Custom Material implementation
└── shaders/
    └── custom.wgsl      # WGSL shader definitions
```

## Configuration

```
Cargo.toml              # Rust dependencies
build.rs (optional)     # Build script for shader compilation
```

## Output

```
web/                    # Generated WASM + JS bindings
target/                 # Rust build artifacts
```

## Documentation

```
README.md               # Project overview
.kiro/
├── steering/           # Project-wide guidance
└── specs/              # Feature specifications
    └── blocker-check/
        ├── requirements.md
        ├── design.md
        ├── tasks.md
        ├── tasks.json
        └── evals.md
```

## Documentation Rules

- All project documentation in `.kiro/` must follow the specification's language setting
-apid documentation in Japanese
- Technical specifications should be precise and actionable
- Include code examples where helpful
