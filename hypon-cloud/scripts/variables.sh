#Names for Daily Sensors
declare SOLAR_PRODUCTION_SENSOR_NAME="sensor.solar_generated_today"
declare GRID_IMPORT_SENSOR_NAME="sensor.grid_import_today"
declare GRID_EXPORT_SENSOR_NAME="sensor.grid_export_amount"
declare ENERGY_CONSUMPTION_TODAY_SENSOR_NAME="sensor.energy_consumption_today"
declare SOLAR_USED_TODAY_SENSOR_NAME="sensor.solar_used_today"
declare BATTERY_USED_TODAY_SENSOR_NAME="sensor.battery_used_today"
declare SOLAR_CHARGE_USED_TODAY_SENSOR_NAME="sensor.solar_battery_charge_today"
declare SOLAR_PV_TODAY_SENSOR_NAME="sensor.solar_pv_generated_today"

#Names for Real Time Sensors
declare SOLAR_PRODUCTION_REAL_TIME_NAME="sensor.solar_energy_now"
declare GRID_IMPORT_REAL_TIME_NAME="sensor.grid_import_now"
declare GRID_EXPORT_REAL_TIME_NAME="sensor.grid_export_now"
declare POWER_LOAD_REAL_TIME_NAME="sensor.power_load_now"
declare BATTERY_USE_REAL_TIME_NAME="sensor.battery_power_flow_now"
declare BATTERY_CHARGING_REAL_TIME_NAME="sensor.battery_charging_power_now"
declare BATTERY_DISCHARGING_REAL_TIME_NAME="sensor.battery_discharging_power_now"
declare BATTERY_SOC_REAL_TIME_NAME="sensor.battery_charge_now"

#Template Values for Daily Sensors
declare SOLAR_PRODUCTION_TODAY_TEMPLATE='{"state": "unknown", "attributes": {"state_class": "total_increasing","unit_of_measurement": "kWh","device_class": "energy","friendly_name": "System production today"}}'
declare GRID_IMPORT_TODAY_TEMPLATE='{"state": "unknown","attributes": {"state_class": "total_increasing","unit_of_measurement": "kWh","device_class": "energy","friendly_name": "Grid Import today"}}'
declare GRID_EXPORT_TODAY_TEMPLATE='{"state": "unknown","attributes": {"state_class": "total_increasing","unit_of_measurement": "kWh","device_class": "energy","friendly_name": "Grid Export Amount"}}'
declare ENERGY_CONSUMPTION_TODAY_TEMPLATE='{"state": "unknown","attributes": {"state_class": "total_increasing","unit_of_measurement": "kWh","device_class": "energy","friendly_name": "Energy Consumption today"}}'
declare SOLAR_USED_TODAY_TEMPLATE='{"state": "unknown","attributes": {"state_class": "total_increasing","unit_of_measurement": "kWh","device_class": "energy","friendly_name": "Solar Used Today"}}'
declare BATTERY_USED_TODAY_TEMPLATE='{"state": "unknown","attributes": {"state_class": "total_increasing","unit_of_measurement": "kWh","device_class": "energy","friendly_name": "Battery Discharged Today"}}'
declare SOLAR_PV_TODAY_TEMPLATE='{"state": "unknown","attributes": {"state_class": "total_increasing","unit_of_measurement": "kWh","device_class": "energy","friendly_name": "Solar PV Generated Today"}}'
declare SOLAR_CHARGE_USED_TODAY_TEMPLATE='{"state": "unknown","attributes": {"state_class": "total_increasing","unit_of_measurement": "kWh","device_class": "energy","friendly_name": "Solar to Battery Used Today"}}'

#Template Values for Real Time Sensors
declare SOLAR_PRODUCTION_REAL_TIME_TEMPLATE='{"state": "unknown","attributes": {"state_class": "measurement","unit_of_measurement": "W","device_class": "power","friendly_name": "Solar Energy Realtime"}}'
declare GRID_IMPORT_REAL_TIME_TEMPLATE='{"state": "unknown","attributes": {"state_class": "measurement","unit_of_measurement": "W","device_class": "power","friendly_name": "Grid Import Now"}}'
declare GRID_EXPORT_REAL_TIME_TEMPLATE='{"state": "unknown","attributes": {"state_class": "measurement","unit_of_measurement": "W","device_class": "power","friendly_name": "Grid Export Now"}}'
declare POWER_LOAD_REAL_TIME_TEMPLATE='{"state": "unknown","attributes": {"state_class": "measurement","unit_of_measurement": "W","device_class": "power","friendly_name": "House Consumption Now"}}'
declare BATTERY_USE_REAL_TIME_TEMPLATE='{"state": "unknown","attributes": {"state_class": "measurement","unit_of_measurement": "W","device_class": "power","friendly_name": "Battery Power Flow Now"}}'
declare BATTERY_CHARGING_REAL_TIME_TEMPLATE='{"state": "unknown","attributes": {"state_class": "measurement","unit_of_measurement": "W","device_class": "power","friendly_name": "Battery Charging Power Now"}}'
declare BATTERY_DISCHARGING_REAL_TIME_TEMPLATE='{"state": "unknown","attributes": {"state_class": "measurement","unit_of_measurement": "W","device_class": "power","friendly_name": "Battery Discharging Power Now"}}'
declare BATTERY_SOC_REAL_TIME_TEMPLATE='{"state": "unknown","attributes": {"state_class": "measurement","unit_of_measurement": "%","device_class": "battery","friendly_name": "Battery Charge Now"}}'
