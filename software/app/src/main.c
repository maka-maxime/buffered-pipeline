#include <stdio.h>
#include <unistd.h>
#include "niosv_hdmi.h"

int main()
{
    while(1) {
        niosv_hdmi_setup();
        usleep(5000000);
    }
    return 0;
}