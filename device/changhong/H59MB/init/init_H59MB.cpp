/*
   Minimal H59MB (Changhong C02) init extension for libinit_msm8909
 */

#include <cstdlib>
#include <string>
#define _REALLY_INCLUDE_SYS__SYSTEM_PROPERTIES_H_
#include <sys/_system_properties.h>

#include "vendor_init.h"
#include "property_service.h"
#include "log.h"
#include "util.h"

#include "init_msm8909.h"

void property_override(char const prop[], char const value[])
{
    prop_info *pi;

    pi = (prop_info*) __system_property_find(prop);
    if (pi)
        __system_property_update(pi, value, strlen(value));
    else
        __system_property_add(prop, strlen(prop), value, strlen(value));
}

void init_target_properties()
{
    property_set("qemu.hw.mainkeys", "1");
    property_set("persist.radio.multisim.config", "dsds");
    property_set("ro.telephony.ril.config", "simactivation");
    property_set("ro.config.dsds_mode", "umts_gsm");
}
