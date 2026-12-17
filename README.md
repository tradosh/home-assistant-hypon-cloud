# Hypon Cloud Addon for Home Assistant

This repository contains a Hypon cloud integration for Home Assistant.  This is provided without warranty and is for personal use only.

## Installation

### Method 1: Add-on Repository

1.	In Home Assistant go to: Settings → Add-ons → Add-on store → ⋮ → Repositories
2.	Paste this URL:
```https://github.com/tradosh/home-assistant-hypon-cloud```
3. Find **Hypon Cloud TR** under “Hypon Cloud Addon for Home Assistant” and click **Install**.

[![Open your Home Assistant instance and show the add add-on repository dialog with a specific repository URL.](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Ftradosh%2Fhome-assistant-hypon-cloud)

### Method 2: Manual Installation

1. Clone this repository to your local machine:
git clone https://github.com/tradosh/home-assistant-hypon-cloud hypon_cloud
cd into the hypon_cloud folder

2. from the top level of the repository run `scp -r -O hypon-cloud [user]@[ip]:/addons`
    Note:: Please ensure you have the ssh plugin installed in home assistant with sftp enabled.  Instructions can be found [here](https://community.home-assistant.io/t/home-assistant-community-add-on-ssh-web-terminal/33820)

3. Navigate in your Home Assistant frontend to **Settings** -> **Add-ons** -> **Add-on Store** -> **Select 3 button menu** -> **Check for updates** 

4. Install the Hypon Cloud Addon. Ensuring the following configuration is set:
    - `username` - Your Hypon Cloud username
    - `password` - Your Hypon Cloud password
    - `system_id` - The system ID of the Hypon device you wish to control (this can be found in the Hypon Cloud dashboard)
    - `refresh_time` - The time in seconds between each refresh of the Hypon Cloud Data

## Sensors 
The following sensors are available once the addon is installed:

### Daily Sensors
- `sensor.solar_generated_today` - System production today (`kwhac`): solar plus battery output, matching "System Production" on hypon.cloud. Not solar alone
- `sensor.solar_pv_generated_today` - PV generation today (`pvkwh`); use this for Solar in the HA Energy dashboard
- `sensor.grid_import_today` - Total grid import today from the meter (`kwhimp`), including grid charging of the battery
- `sensor.grid_export_amount` - Total grid export today from the meter (`kwhexp`)
- `sensor.energy_consumption_today` - The total house consumption today (`load`)
- `sensor.solar_used_today` - Solar energy used by the house today (`load_from_pv`)
- `sensor.battery_used_today` - Battery discharged today (`batdischakwh`)
- `sensor.solar_battery_charge_today` - Solar energy sent to the battery today (`pv_to_bat`)

### Real Time Sensors
- `sensor.solar_energy_now` - PV power now (W, `power_pv`)
- `sensor.grid_import_now` - Grid import power now (W, `meter_power` when positive, otherwise 0)
- `sensor.grid_export_now` - Grid export power now (W, `meter_power` when negative, as a positive number, otherwise 0)
- `sensor.power_load_now` - House consumption now (W, `power_load`)
- `sensor.battery_power_flow_now` - Battery power now (W, `power_bat` or `w_cha`): positive = discharging, negative = charging
- `sensor.battery_charging_power_now` - Battery charging power now (W, 0 when not charging)
- `sensor.battery_discharging_power_now` - Battery discharging power now (W, 0 when not discharging)
- `sensor.battery_charge_now` - Battery state of charge (%, `soc`)

### Energy dashboard

| Energy dashboard slot | Sensor |
|---|---|
| Grid consumption | `sensor.grid_import_today` |
| Return to grid | `sensor.grid_export_amount` |
| Solar production | `sensor.solar_pv_generated_today` |
| Energy out of battery | `sensor.battery_used_today` |
| Energy into battery | An Integral helper on `sensor.battery_charging_power_now` (see below) |

Hypon's API doesn't report battery energy charged (`batchakwh` is always 0), so create it in Home Assistant: **Settings → Devices & services → Helpers → Create helper → Integral sensor**, input `sensor.battery_charging_power_now`, method **Left**, metric prefix **k**, time unit **Hours**. The add-on polls every `refresh_time` seconds, so a shorter refresh gives a more accurate total.

Hypon fields that are present but not usable: `batchakwh` and `load_from_bat` are always 0, and `load_from_grid` is calculated as `load - load_from_pv`, so it counts battery supply as grid.

## MQTT Device Controls (Option 2)

This add-on exposes TimeMode controls as MQTT discovery entities so you configure schedules from Home Assistant devices/entities (not add-on options).
Each slot (`1` to `4`) stores its own independent `mode`, `power`, `start`, and `end` values.

Required add-on options:

- `enable_mqtt_controls` - Enable MQTT discovery and command listener.
- `inverter_sn` - Inverter serial number used in Hypon API payloads. Use the inverter's serial, not the battery's (hypon.cloud lists both).
- `config_put_endpoint` - API path for config writes. Default `/inverter/config`.
- `config_put_method` - API method for config writes. Default `PUT`.
- `mqtt_host` - MQTT broker host (for Home Assistant Mosquitto add-on, use `core-mosquitto`).
- `mqtt_port` - MQTT broker port, default `1883`.
- `mqtt_username` / `mqtt_password` - Optional MQTT auth.
- `mqtt_discovery_prefix` - Discovery prefix, default `homeassistant`.
- `mqtt_base_topic` - Base topic for state/command topics, default `hypon_cloud`.
- `mqtt_apply_on_change` - If `true`, each control change is pushed immediately to Hypon API. If `false`, use the `Apply Selected Slot Settings` button entity.
- `mqtt_sync_from_hypon` - If `true`, periodically read TimeMode slot configuration from Hypon and refresh MQTT state.
- `mqtt_sync_interval` - Sync interval in seconds for slot reads (`60` to `86400`, default `7200` = 120 minutes).

Quick setup:

1. Install and configure the Mosquitto broker add-on in Home Assistant.
2. Confirm MQTT integration is enabled in Home Assistant.
3. Set add-on options: `inverter_sn`, `enable_mqtt_controls: true`, and MQTT broker credentials/host.
4. Restart this add-on.
5. In Home Assistant, open Devices and find the Hypon inverter device created via MQTT discovery.

How to use from Home Assistant:

- `Slot Number` - Choose which slot (`1` to `4`) you are editing.
- `Enable Disable Slot` - `set` to create/update slot, `disable` to disable selected slot.
- `Slot Mode - Charge/Discharge` - Charge or discharge for the selected slot.
- `Slot Start Time` / `Slot End Time` - Time window for the selected slot.
- `Slot Power (%)` - Charge/discharge power for the selected slot as a percentage (0-100).
- Day switches: `Slot Day Monday`, `Slot Day Tuesday`, `Slot Day Wednesday`, `Slot Day Thursday`, `Slot Day Friday`, `Slot Day Saturday`, `Slot Day Sunday` - tick on/off to control which days the selected slot runs.
- `Apply Selected Slot Settings` - Send current selected-slot settings to Hypon when `mqtt_apply_on_change` is `false`.
- `Disable Selected Slot` - Sends `disableTimeMode` for the selected slot immediately.

Apply progress feedback in Home Assistant:

- `0 Apply In Progress` (binary sensor) - `ON` while an update is being applied.
- `0 Apply Status` (sensor) - shows progress text such as sending request, waiting for response, confirmed, or timed out.
- `0 Sync Status` (sensor) - shows periodic sync progress/results for `TimeMode1..4` endpoint polling.
- `Slot 1 Enabled`, `Slot 2 Enabled`, `Slot 3 Enabled`, `Slot 4 Enabled` (binary sensors) - read-only enabled state per slot from MQTT state (`ON` when `time_enable=1`, `OFF` when disabled).

After sending the update, the add-on polls:

- `https://api.hypon.cloud/v2/inverter/<inverter_sn>/response`

for up to 60 seconds. This endpoint always returns HTTP 200 (it reports `"failed!"` when idle), so an update only counts as confirmed when the response data doesn't report a failure. `0 Apply Status` shows the inverter's last response either way.

Edits you haven't applied yet are kept: the background sync skips any slot with unapplied changes until you apply it or restart the add-on.

Background slot sync endpoint:

- `https://api.hypon.cloud/v2/inverter/<inverter_sn>/config/TimeModeX`

where `X` is `1` to `4`. The add-on polls these endpoints on the configured interval and updates the MQTT slot entities to reflect inverter-side state.
