#!/system/bin/sh
#
# Copyright (C) 2026 EPAM Systems
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# Seed Settings.Global.car_data_subscription_status ([G-0-568]) so the key
# always exists on the device.
#   1 = no subscription, 2 = trial, 3 = active
#
# The value is only written when it is missing, so a value later updated by an
# OEM subscription source is preserved across reboots.

KEY=car_data_subscription_status
DEFAULT_VALUE=2
TAG=car_data_subscription

current="$(/system/bin/settings get global "${KEY}" 2>/dev/null)"

case "${current}" in
    1|2|3)
        log -t "${TAG}" "${KEY}=${current} already set, leaving unchanged"
        exit 0
        ;;
esac

/system/bin/settings put global "${KEY}" "${DEFAULT_VALUE}"
result="$(/system/bin/settings get global "${KEY}" 2>/dev/null)"

if [ "${result}" = "${DEFAULT_VALUE}" ]; then
    log -t "${TAG}" "${KEY} initialised to ${result}"
else
    log -t "${TAG}" "failed to set ${KEY} (got '${result}')"
    exit 1
fi
