mapfile -t devices < <(bluetoothctl devices | awk '$1 == "Device" {print $2}')

for device in "${devices[@]}"; do
	bluetoothctl connect ${device}
done
