<#
.SYNOPSIS
    Build script for STM32F769I-DISCO BSP Demo Firmware
.DESCRIPTION
    Compiles the official ST BSP example demonstrating: LCD, Touchscreen,
    Audio, SDRAM, QSPI, SD card, and LED features.
#>
param([switch]$Clean, [switch]$Flash, [switch]$Verbose)
$ErrorActionPreference = "Continue"
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User") + ";C:\Antigravity\oss-cad-suite\lib"


$PROJECT_DIR = $PSScriptRoot
$CUBE_DIR    = "c:\Antigravity\STM32CubeF7"
$BUILD_DIR   = "$PROJECT_DIR\build"
$TARGET      = "stm32f769i_demo"
$CC      = "arm-none-eabi-gcc"
$AS      = "arm-none-eabi-gcc"
$OBJCOPY = "arm-none-eabi-objcopy"
$SIZE    = "arm-none-eabi-size"
$OPENOCD = "C:\Antigravity\oss-cad-suite\bin\openocd.exe"
$OPENOCD_SCRIPTS = "C:\Antigravity\oss-cad-suite\share\openocd\scripts"

$MCU = "-mcpu=cortex-m7 -mthumb -mfpu=fpv5-d16 -mfloat-abi=hard"
$DEFS = "-DUSE_HAL_DRIVER -DSTM32F769xx -DUSE_STM32F769I_DISCO -DTS_MULTI_TOUCH_SUPPORTED=1"
$INCS = @(
    "$PROJECT_DIR\inc",
    "$CUBE_DIR\Drivers\STM32F7xx_HAL_Driver\Inc",
    "$CUBE_DIR\Drivers\STM32F7xx_HAL_Driver\Inc\Legacy",
    "$CUBE_DIR\Drivers\CMSIS\Device\ST\STM32F7xx\Include",
    "$CUBE_DIR\Drivers\CMSIS\Include",
    "$CUBE_DIR\Drivers\BSP\STM32F769I-Discovery",
    "$CUBE_DIR\Drivers\BSP\Components\Common",
    "$CUBE_DIR\Drivers\BSP\Components\otm8009a",
    "$CUBE_DIR\Drivers\BSP\Components\adv7533",
    "$CUBE_DIR\Drivers\BSP\Components\wm8994",
    "$CUBE_DIR\Drivers\BSP\Components\ft6x06",
    "$CUBE_DIR\Drivers\BSP\Components\n25q512a",
    "$CUBE_DIR\Drivers\BSP\Components\mx25l512",
    "$CUBE_DIR\Utilities\Fonts",
    "$CUBE_DIR\Utilities\Log"
) | ForEach-Object { "-I`"$_`"" }
$INCSTR = $INCS -join " "

$CFLAGS  = "$MCU -Wall -fdata-sections -ffunction-sections -Os -g $DEFS $INCSTR"
$ASFLAGS = "$MCU -x assembler-with-cpp $DEFS"
$LDSCRIPT = "$CUBE_DIR\Projects\STM32F769I-Discovery\Examples\BSP\SW4STM32\STM32769I-Discovery\STM32F769NIHx_FLASH.ld"
$LDFLAGS = "$MCU -T`"$LDSCRIPT`" --specs=nosys.specs --specs=nano.specs -Wl,--gc-sections -lc -lm -lnosys -Wl,-Map=`"$BUILD_DIR\$TARGET.map`",--cref"

# All source files
$APP_SRCS = @(
    # App
    "$PROJECT_DIR\src\main.c",
    "$PROJECT_DIR\src\stm32f7xx_it.c",
    "$PROJECT_DIR\src\system_stm32f7xx.c",
    "$PROJECT_DIR\src\lcd.c",
    "$PROJECT_DIR\src\touchscreen.c",
    "$PROJECT_DIR\src\audio_play.c",
    "$PROJECT_DIR\src\audio_loopback.c",
    "$PROJECT_DIR\src\sdram.c",
    "$PROJECT_DIR\src\qspi.c",
    "$PROJECT_DIR\src\sd.c",
    "$PROJECT_DIR\src\log.c",
    "$PROJECT_DIR\src\syscalls.c"
)

$CUBE_SRCS = @(
    # BSP
    "Drivers\BSP\STM32F769I-Discovery\stm32f769i_discovery.c",
    "Drivers\BSP\STM32F769I-Discovery\stm32f769i_discovery_lcd.c",
    "Drivers\BSP\STM32F769I-Discovery\stm32f769i_discovery_ts.c",
    "Drivers\BSP\STM32F769I-Discovery\stm32f769i_discovery_audio.c",
    "Drivers\BSP\STM32F769I-Discovery\stm32f769i_discovery_sdram.c",
    "Drivers\BSP\STM32F769I-Discovery\stm32f769i_discovery_qspi.c",
    "Drivers\BSP\STM32F769I-Discovery\stm32f769i_discovery_sd.c",
    "Drivers\BSP\STM32F769I-Discovery\stm32f769i_discovery_eeprom.c",
    # Components
    "Drivers\BSP\Components\otm8009a\otm8009a.c",
    "Drivers\BSP\Components\adv7533\adv7533.c",
    "Drivers\BSP\Components\ft6x06\ft6x06.c",
    "Drivers\BSP\Components\wm8994\wm8994.c",
    # HAL
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_cortex.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_rcc.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_rcc_ex.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_gpio.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_dma.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_dma2d.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_dma_ex.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_pwr.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_pwr_ex.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_flash.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_flash_ex.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_i2c.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_i2c_ex.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_ltdc.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_ltdc_ex.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_dsi.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_tim.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_tim_ex.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_sai.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_sai_ex.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_uart.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_sdram.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_qspi.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_sd.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_dcmi.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_dcmi_ex.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_nor.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_sram.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_i2s.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_hal_dfsdm.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_ll_fmc.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_ll_sdmmc.c",
    "Drivers\STM32F7xx_HAL_Driver\Src\stm32f7xx_ll_usb.c",
    # Utilities
    "Utilities\Log\lcd_log.c"
) | ForEach-Object { "$CUBE_DIR\$_" }

$C_SRCS = $APP_SRCS + $CUBE_SRCS

$ASM_SRC = "$CUBE_DIR\Projects\STM32F769I-Discovery\Examples\BSP\SW4STM32\startup_stm32f769xx.s"

# === Build ===
Write-Host ""
Write-Host "================================================" -ForegroundColor Cyan
Write-Host "  STM32F769I-DISCO BSP Demo - Build System" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan

$gccVer = & $CC --version 2>&1 | Select-Object -First 1
Write-Host "  Toolchain: $gccVer" -ForegroundColor DarkGray

if ($Clean -and (Test-Path $BUILD_DIR)) {
    Remove-Item -Recurse -Force $BUILD_DIR
    Write-Host "  [CLEAN] Build directory removed" -ForegroundColor Yellow
}
if (-not (Test-Path $BUILD_DIR)) { New-Item -ItemType Directory -Path $BUILD_DIR -Force | Out-Null }

# Check sources
$missing = $C_SRCS | Where-Object { -not (Test-Path $_) }
if ($missing) {
    Write-Host "[ERROR] Missing files:" -ForegroundColor Red
    $missing | ForEach-Object { Write-Host "  $_" -ForegroundColor Red }
    exit 1
}
Write-Host "  [OK] All $($C_SRCS.Count + 1) source files found" -ForegroundColor Green

# Compile C
$objects = @()
$total = $C_SRCS.Count + 1
Write-Host ""
Write-Host "[BUILD] Compiling..." -ForegroundColor Cyan
for ($i = 0; $i -lt $C_SRCS.Count; $i++) {
    $src = $C_SRCS[$i]
    $name = Split-Path $src -Leaf
    $obj = "$BUILD_DIR\$([IO.Path]::GetFileNameWithoutExtension($name)).o"
    if ((Test-Path $obj) -and ((Get-Item $obj).LastWriteTime -gt (Get-Item $src).LastWriteTime)) {
        $objects += $obj; continue
    }
    $pct = [math]::Round((($i+1)/$total)*100)
    Write-Host ("  [{0,3}%] CC  {1}" -f $pct, $name) -ForegroundColor White
    $cmd = "& `"$CC`" $CFLAGS -c `"$src`" -o `"$obj`" 2>&1"
    $out = Invoke-Expression $cmd
    if ($LASTEXITCODE -ne 0) { Write-Host "  [FAIL] $name" -ForegroundColor Red; $out | Write-Host; exit 1 }
    $objects += $obj
}

# Assemble startup
$asmObj = "$BUILD_DIR\startup_stm32f769xx.o"
Write-Host "  [100%] AS  startup_stm32f769xx.s" -ForegroundColor White
$out = Invoke-Expression "& `"$AS`" $ASFLAGS -c `"$ASM_SRC`" -o `"$asmObj`" 2>&1"
if ($LASTEXITCODE -ne 0) { Write-Host "  [FAIL] startup" -ForegroundColor Red; $out | Write-Host; exit 1 }
$objects += $asmObj

# Link
Write-Host ""
Write-Host "[LINK] Linking $TARGET.elf..." -ForegroundColor Cyan
$objStr = ($objects | ForEach-Object { "`"$_`"" }) -join " "
$argsStr = "$objStr $LDFLAGS -o `"$BUILD_DIR\$TARGET.elf`""
if ((Start-Process -FilePath $CC -ArgumentList $argsStr -NoNewWindow -Wait -PassThru).ExitCode -ne 0) { Write-Host "[FAIL] Link error" -ForegroundColor Red; exit 1 }
Write-Host "[LINK] OK" -ForegroundColor Green

# Generate bin/hex
& $OBJCOPY -O binary "$BUILD_DIR\$TARGET.elf" "$BUILD_DIR\$TARGET.bin"
& $OBJCOPY -O ihex "$BUILD_DIR\$TARGET.elf" "$BUILD_DIR\$TARGET.hex"

# Size
Write-Host ""
& $SIZE "$BUILD_DIR\$TARGET.elf"
$binSize = (Get-Item "$BUILD_DIR\$TARGET.bin").Length
Write-Host ("  Binary: {0:N1} KB / 2048 KB Flash" -f ($binSize/1024)) -ForegroundColor White

# Flash
if ($Flash) {
    Write-Host ""
    Write-Host "[FLASH] Programming via OpenOCD + ST-LINK..." -ForegroundColor Cyan
    $FIRMWARE_FWD = "$BUILD_DIR\$TARGET.elf" -replace '\\', '/'
    & $OPENOCD -s $OPENOCD_SCRIPTS -f board/stm32f769i-disco.cfg -c "program `"$FIRMWARE_FWD`" verify reset exit"
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[FLASH] Success! Demo is running on the board." -ForegroundColor Green
    } else {
        Write-Host "[FLASH] Error - check ST-LINK USB connection" -ForegroundColor Red; exit 1
    }
}

Write-Host ""
Write-Host "================================================" -ForegroundColor Cyan
Write-Host "  Build complete! Run: .\build.ps1 -Flash" -ForegroundColor Green
Write-Host "================================================" -ForegroundColor Cyan
