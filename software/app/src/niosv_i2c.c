#include "niosv_i2c.h"

#include <stdio.h>

ALT_AVALON_I2C_STATUS_CODE niosv_i2c_write(ALT_AVALON_I2C_DEV_t* dev, alt_u8 address, alt_u8 data)
{
    ALT_AVALON_I2C_STATUS_CODE status;
    alt_u8 txbuffer[2];
    txbuffer[0] = address;
    txbuffer[1] = data;
    printf("Writing value [0x%x] to address [0x%x]...", data, address);
    status = alt_avalon_i2c_master_tx(dev,txbuffer,2,ALT_AVALON_I2C_NO_INTERRUPTS);
    if (status!=ALT_AVALON_I2C_SUCCESS)
        printf("Error (%ld).\n", (long)status);
    else
        printf("OK.\n");
    return status;
}
