#pragma once
#include <altera_avalon_i2c_regs.h>
#include <altera_avalon_i2c.h>

ALT_AVALON_I2C_STATUS_CODE niosv_i2c_write(ALT_AVALON_I2C_DEV_t* dev, alt_u8 address, alt_u8 data);