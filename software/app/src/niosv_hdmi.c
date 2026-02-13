#include "niosv_hdmi.h"

#include <stdio.h>
#include "niosv_i2c.h"

static const alt_u8 HDMI_CTL_ADDR = 0x39;//0x39
void niosv_hdmi_setup()
{
    printf("Configuring ADV7513 through I2C...\n");
    ALT_AVALON_I2C_DEV_t *i2c_dev;
    ALT_AVALON_I2C_MASTER_CONFIG_t cfg;
    i2c_dev = alt_avalon_i2c_open(I2C_NAME);
    if (NULL==i2c_dev)
    {
    printf("Error: Cannot find %s\n", I2C_NAME);
    }
    alt_avalon_i2c_master_config_speed_set(i2c_dev, &cfg, 100000);
    alt_avalon_i2c_master_config_set(i2c_dev, &cfg);
    alt_avalon_i2c_master_target_set(i2c_dev,HDMI_CTL_ADDR);

    niosv_i2c_write(i2c_dev, 0x15, 0x00); // 444 RGB input
    niosv_i2c_write(i2c_dev, 0x16, 0x60); // RGB 444
    niosv_i2c_write(i2c_dev, 0x18, 0x46); // Disable CSC
    niosv_i2c_write(i2c_dev, 0x41, 0x10); // Power down control
    niosv_i2c_write(i2c_dev, 0x49, 0xA8); // ADI recommended write
    niosv_i2c_write(i2c_dev, 0x4C, 0x00); // 8-bit Output (Set to 0x16 for 12 bit)
    niosv_i2c_write(i2c_dev, 0x96, 0x20); // HPD interrupt clear
    niosv_i2c_write(i2c_dev, 0x98, 0x03); // ADI recommended write
    niosv_i2c_write(i2c_dev, 0x99, 0x02); // ADI recommended write - lock count limit
    niosv_i2c_write(i2c_dev, 0x9C, 0x30); // PLL filter R1 value
    niosv_i2c_write(i2c_dev, 0x9D, 0x61); // Set clock divide
    niosv_i2c_write(i2c_dev, 0xA2, 0xA4); // ADI recommended write
    niosv_i2c_write(i2c_dev, 0xA3, 0xA4); // ADI recommended write
    niosv_i2c_write(i2c_dev, 0xA5, 0x44); // ADI recommended write
    niosv_i2c_write(i2c_dev, 0xAB, 0x40); // ADI recommended write
    niosv_i2c_write(i2c_dev, 0xAF, 0x14); // Select DVI mode
    niosv_i2c_write(i2c_dev, 0xDE, 0x9C); // ADI recommended write
    niosv_i2c_write(i2c_dev, 0xBA, 0xA0); // Adjust clock delay
    niosv_i2c_write(i2c_dev, 0xD1, 0xFF); // ADI recommended write
    niosv_i2c_write(i2c_dev, 0xE4, 0x60); // VCO_Swing_Reference_Voltage
    niosv_i2c_write(i2c_dev, 0xFA, 0x7D); // Number of times to look for good phase
    niosv_i2c_write(i2c_dev, 0x01, 0x00); // 20 bit N used with CTS to regenerate the audio clock in the receiver
    niosv_i2c_write(i2c_dev, 0x02, 0x18); // 20 bit N used with CTS to regenerate the audio clock in the receiver
    niosv_i2c_write(i2c_dev, 0x03, 0x00); // 20 bit N used with CTS to regenerate the audio clock in the receiver

    printf("Done.\n");
}