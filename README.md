# STM32F769I-DISCO BSP Demo Firmware

This project is a bare-metal demo for the **STM32F769I-Discovery** board, based on the official ST BSP (Board Support Package) examples. It demonstrates key peripherals including the DSI LCD, capacitive touchscreen, audio codec, SDRAM, QSPI Flash, and SD card.

## 🛠️ Build System

The project uses a custom PowerShell build script that invokes the **ARM GNU Toolchain**.

### Prerequisites

- **ARM GNU Toolchain** (`arm-none-eabi-gcc`) installed and in your PATH.
- **OpenOCD** (via `oss-cad-suite`) for flashing.

### Compiling and Flashing

To build and flash the firmware in one step:

```powershell
.\build.ps1 -Clean -Flash
```

- `-Clean`: Removes the `build/` directory before starting.
- `-Flash`: Automatically programs the board via ST-LINK after a successful build.

## 💻 IDE Setup (VS Code)

This repository is optimized for **Clangd** to provide high-quality code completion and linting for embedded C.

### Configuration Files

- **`.clangd`**: Configures the language server for the `arm-none-eabi` target and forces `gcc` driver mode.
- **`compile_flags.txt`**: Provides the exact include paths and definitions used by the build script.

If you encounter "Unknown compiler" errors, ensure the **Clangd** extension is installed and restart the language server.

## 📂 Project Structure

- `src/`: Main application logic and peripheral drivers.
- `inc/`: Application headers.
- `build.ps1`: Automated build and deployment script.
- `STM32F769NIHx_FLASH.ld`: Linker script for the STM32F769NI microcontroller.
