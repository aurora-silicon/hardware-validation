# J614s internal storage and memory parts, 2027-01-01

Read on a MacBook Pro 14-inch M4 Pro (`apple,j614s`, `apple,t6040`) running
Arch Linux ARM with Omarchy (`4.6.0.r10198.g655b135-1`, kernel
`7.3.0-24-1-ARCH`).

Linux reports 12 CPUs online (`0-11`, 8 performance and 4 efficiency cores)
and DMI reports a 24 GiB memory device; this identifies the `m4-pro-12c16g`
variant.

## Internal storage

`/sys/class/nvme/nvme0/` reports:

```text
model=APPLE SSD AP0512Z
firmware_rev=241.60.3
transport=apple-nvme
```

The controller exposes three namespaces: `nvme0n1` (977105064 sectors),
`nvme0n2` (6144 sectors) and `nvme0n3` (262144 sectors).

## Memory

`udevadm info -q property -p /sys/devices/virtual/dmi/id` reports one memory
device:

```text
MEMORY_ARRAY_NUM_DEVICES=1
MEMORY_DEVICE_0_MANUFACTURER=Micron
MEMORY_DEVICE_0_SIZE=25769803776
MEMORY_DEVICE_0_TYPE=LPDDR5
MEMORY_DEVICE_0_SPEED_MTS=8533
MEMORY_DEVICE_0_CONFIGURED_SPEED_MTS=8533
MEMORY_DEVICE_0_FORM_FACTOR=Row Of Chips
```

`25769803776` bytes is 24 GiB.

## Speaker amplifiers

Six `sn012776` devices are present on I²C and bound to `tas2764`:

```text
0-0038 name=sn012776 modalias=of:NcodecT(null)Cti,sn012776Cti,tas2764 driver=tas2764
0-0039 name=sn012776 modalias=of:NcodecT(null)Cti,sn012776Cti,tas2764 driver=tas2764
0-003a name=sn012776 modalias=of:NcodecT(null)Cti,sn012776Cti,tas2764 driver=tas2764
2-003b name=sn012776 modalias=of:NcodecT(null)Cti,sn012776Cti,tas2764 driver=tas2764
2-003c name=sn012776 modalias=of:NcodecT(null)Cti,sn012776Cti,tas2764 driver=tas2764
2-003d name=sn012776 modalias=of:NcodecT(null)Cti,sn012776Cti,tas2764 driver=tas2764
```

## Headphone codec

The CS42L84 codec is bound at I²C address `1-004b`:

```text
1-004b name=cs42l84 modalias=of:NcodecT(null)Ccirrus,cs42l84 driver=cs42l84
```

## USB-C controllers

Four `sn201202x` controllers are bound on SPMI:

```text
1-08 driver=sn201202x
1-0a driver=sn201202x
1-0c driver=sn201202x
2-0c driver=sn201202x
```

## NFC

The Stockholm NFC controller is bound at SPMI `7-09`:

```text
7-09 name= modalias= driver=apple-stockholm
```

Its `uevent` reports `OF_COMPATIBLE_0=apple,stockholm-nci` on
`/spmi@510914000/nfc@9`.

Serial numbers and other per-machine identifiers were omitted.
