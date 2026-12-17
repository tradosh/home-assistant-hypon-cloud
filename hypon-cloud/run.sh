#!/usr/bin/with-contenv bashio

source scripts/home-assistant.sh
source scripts/hypon.sh
source scripts/mqtt.sh
source scripts/variables.sh

loadSensorData() {
  authToken=$1

  while true
  do
  	solarData=$(retrieveSolarData "$authToken")
  	realTimeData=$(retrieveRealTimeSolarData "$authToken")

    if ! echo "$solarData" | jq -e . >/dev/null 2>&1; then
      bashio::log.error "Invalid JSON from daily data endpoint, refreshing auth token"
      bashio::log.debug "Daily data raw response: $solarData"
      authToken=$(loginHypon) || true
      sleep "$(bashio::config 'refresh_time')" & wait $!
      continue
    fi

    if ! echo "$realTimeData" | jq -e . >/dev/null 2>&1; then
      bashio::log.error "Invalid JSON from realtime endpoint, refreshing auth token"
      bashio::log.debug "Realtime raw response: $realTimeData"
      authToken=$(loginHypon) || true
      sleep "$(bashio::config 'refresh_time')" & wait $!
      continue
    fi

		solarDataResponseCode=$(echo "$solarData" | jq -r '.code // "unknown"')

    bashio::log.debug "Response Code From loading solar data: $solarDataResponseCode"

    if [ "$solarDataResponseCode" = "20000" ]; then
      bashio::log.debug "Data retrieved successfully: $solarData"

      bashio::log.info "Updating Daily Sensors"
      update-sensor "$SOLAR_PRODUCTION_TODAY_TEMPLATE" "$(echo "$solarData" | jq -r '.data.kwhac')" $SOLAR_PRODUCTION_SENSOR_NAME
      # Meter totals (kwhimp/kwhexp) include grid charging of the battery;
      # load_from_grid/pv_to_grid only cover energy that went to the house.
      update-sensor "$GRID_IMPORT_TODAY_TEMPLATE" "$(echo "$solarData" | jq -r '.data.kwhimp // .data.load_from_grid')" $GRID_IMPORT_SENSOR_NAME
      update-sensor "$GRID_EXPORT_TODAY_TEMPLATE" "$(echo "$solarData" | jq -r '.data.kwhexp // .data.pv_to_grid')" $GRID_EXPORT_SENSOR_NAME
      update-sensor "$ENERGY_CONSUMPTION_TODAY_TEMPLATE" "$(echo "$solarData" | jq -r '.data.load')" $ENERGY_CONSUMPTION_TODAY_SENSOR_NAME
      update-sensor "$SOLAR_USED_TODAY_TEMPLATE" "$(echo "$solarData" | jq -r '.data.load_from_pv')" $SOLAR_USED_TODAY_SENSOR_NAME
      update-sensor "$BATTERY_USED_TODAY_TEMPLATE" "$(echo "$solarData" | jq -r '.data.batdischakwh // .data.load_from_bat')" $BATTERY_USED_TODAY_SENSOR_NAME
      update-sensor "$SOLAR_CHARGE_USED_TODAY_TEMPLATE" "$(echo "$solarData" | jq -r '.data.pv_to_bat')" $SOLAR_CHARGE_USED_TODAY_SENSOR_NAME
      update-sensor "$SOLAR_PV_TODAY_TEMPLATE" "$(echo "$solarData" | jq -r '.data.pvkwh // "unknown"')" $SOLAR_PV_TODAY_SENSOR_NAME
    else
      bashio::log.error "Daily data error (code $solarDataResponseCode) - updating auth token"
      authToken=$(loginHypon) || true
    fi

    realTimeResponseCode=$(echo "$realTimeData" | jq -r '.code // "unknown"')
    if [ "$realTimeResponseCode" = "20000" ]; then
      bashio::log.info "Updating Real Time Sensors"
      # meter_power is signed: positive = importing, negative = exporting.
      meterPower=$(echo "$realTimeData" | jq -r '.data.meter_power // empty')
      update-sensor "$SOLAR_PRODUCTION_REAL_TIME_TEMPLATE" "$(echo "$realTimeData" | jq -r '.data.power_pv')" $SOLAR_PRODUCTION_REAL_TIME_NAME
      update-sensor "$GRID_IMPORT_REAL_TIME_TEMPLATE" "$(jq -nr --arg v "$meterPower" '($v | tonumber? // null) as $n | if $n == null then "unknown" elif $n > 0 then $n else 0 end')" $GRID_IMPORT_REAL_TIME_NAME
      update-sensor "$GRID_EXPORT_REAL_TIME_TEMPLATE" "$(jq -nr --arg v "$meterPower" '($v | tonumber? // null) as $n | if $n == null then "unknown" elif $n < 0 then -$n else 0 end')" $GRID_EXPORT_REAL_TIME_NAME
      update-sensor "$POWER_LOAD_REAL_TIME_TEMPLATE" "$(echo "$realTimeData" | jq -r '.data.power_load')" $POWER_LOAD_REAL_TIME_NAME
      # Battery power: positive = discharging, negative = charging (same as HA).
      # Validated against hypon.cloud's power flow, which labels positive w_cha
      # as "Discharging". The API's daily battery-charged total (batchakwh) is
      # always 0, so these split sensors let HA integrate charge/discharge kWh.
      batteryPower=$(echo "$realTimeData" | jq -r '.data.power_bat // .data.w_cha // empty')
      update-sensor "$BATTERY_USE_REAL_TIME_TEMPLATE" "${batteryPower:-unknown}" $BATTERY_USE_REAL_TIME_NAME
      update-sensor "$BATTERY_CHARGING_REAL_TIME_TEMPLATE" "$(jq -nr --arg v "$batteryPower" '($v | tonumber? // null) as $n | if $n == null then "unknown" elif $n < 0 then -$n else 0 end')" $BATTERY_CHARGING_REAL_TIME_NAME
      update-sensor "$BATTERY_DISCHARGING_REAL_TIME_TEMPLATE" "$(jq -nr --arg v "$batteryPower" '($v | tonumber? // null) as $n | if $n == null then "unknown" elif $n > 0 then $n else 0 end')" $BATTERY_DISCHARGING_REAL_TIME_NAME
      update-sensor "$BATTERY_SOC_REAL_TIME_TEMPLATE" "$(echo "$realTimeData" | jq -r '.data.soc // "unknown"')" $BATTERY_SOC_REAL_TIME_NAME
    else
      bashio::log.error "Realtime data error (code $realTimeResponseCode) - updating auth token"
      authToken=$(loginHypon) || true
    fi
  	sleep "$(bashio::config 'refresh_time')" & wait $!
  done
}

shutdown() {
  bashio::log.info "Stopping Hypon Cloud add-on"
  if mqtt_enabled; then
    mqtt_publish "$(mqtt_status_topic)" "offline" true || true
  fi
  trap - TERM INT
  kill 0 2>/dev/null
  exit 0
}
trap shutdown TERM INT

bashio::log.info "Loading Authentication Token"
authToken=""
until [ -n "$authToken" ]; do
  authToken=$(loginHypon) || true
  if [ -z "$authToken" ]; then
    bashio::log.warning "Login failed, retrying in 60 seconds..."
    sleep 60
  fi
done
startMqttControlLoop &
loadSensorData "$authToken"
