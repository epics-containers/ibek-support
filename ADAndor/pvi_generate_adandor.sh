#!/bin/bash

# Generate the PVI device files needed to make some basic auto-generated GUI for the ADAndor areaDetector plugins.

IBS=$(realpath $(dirname ${0}))
if [[ ${IBS} != /workspaces/*/ibek-support/ADAndor ]]; then
    echo "Must be run in ibek-support directory inside a container"
    exit 1
fi

if ! pvi --version; then
    echo "pvi not found"
    echo "please clone pvi into /repos and 'pip install -e /repos/pvi'"
    exit 1
fi

set -e

ADANDOR=/epics/support/ADAndor
cd ${IBS}

# The camera and the Shamrock spectrograph are separate drivers (andorCCDConfig,
# shamrockConfig), loaded by separate entities (andorCCD, shamrock), so each gets
# its own device file. Converting shamrock.template into the ADAndor device made
# the andorCCD PVI reference records an IOC without a Shamrock does not have.
pvi convert device ${IBS} \
    --name ADAndor \
    --header /epics/support/ADAndor/andorApp/src/andorCCD.h \
    --template /epics/support/ADAndor/andorApp/Db/andorCCD.template \

pvi regroup ${IBS}/ADAndor.pvi.device.yaml ${ADANDOR}/andorApp/op/adl/Andor.adl

pvi convert device ${IBS} \
    --name shamrock \
    --label Shamrock \
    --header /epics/support/ADAndor/andorApp/src/shamrock.cpp \
    --template /epics/support/ADAndor/andorApp/Db/shamrock.template \

pvi regroup ${IBS}/shamrock.pvi.device.yaml ${ADANDOR}/andorApp/op/adl/Shamrock.adl

# shamrock derives from asynPortDriver, which has no pvi device file to include
sed -i '/^  - type: Include$/{N;/file_name: asynPortDriver/{N;d}}' ${IBS}/shamrock.pvi.device.yaml

ibek support generate-links $(pwd)
