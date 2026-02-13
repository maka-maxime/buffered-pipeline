# Buffered Pipeline

Buffered Pipeline is a FPGA development project in as part of the Electronical Engineering's degree programme.

This project aims to design a simple video processing pipeline to edit a HDMI video test pattern.

## Hardware

The project is developed on the [Altera MAX10 FPGA Development Kit](https://www.altera.com/products/devkit/po-3022/max-10-fpga-development-kit), with a softcore [NIOS-V/m CPU](https://www.intel.com/content/www/us/en/products/details/fpga/intellectual-property/processors-peripherals/niosv.html) to drive the I²C [ADV7513 HDMI controller]().

<div style="text-align: center;">
    <img src="https://www.altera.com/sites/default/files/offering-assets/image_698c9fc2acb79_max-10-dev-kit-top-photo.jpg" alt="Altera MAX10 DevKit" style="display: block; margin: 0 auto; width: 512px;">
</div>

## Software

The development of the FPGA pipeline is made through [Quartus Prime Lite 25.1](https://www.altera.com/products/development-tools/quartus), with VHDL files, IP cores a BDF top-level design.

The softcore NIOS-V/m CPU is programmed in C through [Visual Studio Code](https://code.visualstudio.com/) with the [Ashling VS Code Extension for Altera FPGAs](https://marketplace.visualstudio.com/items?itemName=Ashling.vscode-altera-fpgas)

## System capabilities

The architecture outputs a video test pattern on a HDMI screen with 3x8-bits RGB.

The design implements a line buffer that will store a complete line of pixels.
The line buffer is based on a 2-ports ALTSYNCRAM IP core with 2048 words of 32 bits.

The architecture converts to grayscal a customizable border stripe of the video test pattern.

## License

Buffered Pipeline is subject to an [MIT license](https://choosealicense.com/licenses/mit/).