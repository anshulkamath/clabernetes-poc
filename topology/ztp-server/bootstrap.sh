#!/bin/bash

# To be filled by Netbox, ideally.
STARTUP_CONFIG_ENDPOINT="http://${TFTP_SERVER}/configs/${HOSTNAME}.cfg"

Cli -p 15 -c "enable" -c "copy ${STARTUP_CONFIG_ENDPOINT} flash:startup-config"
