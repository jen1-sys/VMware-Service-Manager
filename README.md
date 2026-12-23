# VMware Service Manager

**On-demand control of VMware Workstation services, drivers, and selected configuration options on Windows.**

## Purpose

VMware Workstation installs services and drivers for several features, including core VM operation, virtual networking, and USB passthrough. Not every VM needs every feature, and those components do not all need to remain active when they are not being used.

VMware Service Manager lets you start and stop the components you need, when you need them.

The goals are to:

- **Reduce unnecessary resource use** by avoiding services and drivers running without a workload that needs them.
- **Reduce the active attack surface** by keeping unneeded components stopped when possible.
- **Reduce unnecessary driver interactions** that may contribute to conflicts or stability problems.
- **Keep features available on demand** instead of permanently running networking and USB support.

Keeping a component stopped is not a replacement for installing VMware and Windows security updates. It simply limits which components are active at a given time.

## Main menu

The main menu separates VMware into three functional groups: **Core**, **Networking**, and **USB**. Use only the groups required by the VM you intend to run.

| Key | Action | What it does |
|---|---|---|
| `1` | Start core VMware services and drivers | Starts the VMX86 driver and VMware Authorization Service. This is the basic group for running a VM without VMware networking or USB passthrough. |
| `2` | Stop core VMware services and drivers | Stops the core group, but first checks for a running `vmware-vmx.exe`. If a VM is running, the core stop is skipped. |
| `3` | Start VMware networking (NAT only) | Starts the Network Adapter UI, DHCP service, and NAT service. |
| `4` | Stop VMware networking | Stops the DHCP, NAT, Bridge, and Network Adapter UI components. |
| `5` | Start VMware USB support | Starts the USB monitor driver and USB Arbitration Service. |
| `6` | Stop VMware USB support | Checks whether the `vmusb` driver is running. If it is, USB support is left running and the script asks you to disconnect the USB device from the VM first. |
| `7` | Start everything (NAT default) | Starts Core, NAT networking, and USB support. Bridged networking is not included in this NAT-default action. |
| `8` | Stop everything | Stops USB and networking, then stops Core only if no `vmware-vmx.exe` process is detected. The USB safety check can skip stopping USB support. |
| `9` | Show status | Displays the current state of the Core, Networking, and USB services/drivers managed by the script. |
| `B` | Start VMware bridged networking only | Starts the VMware Bridge Service without starting the NAT networking group. |
| `N` | Start VMware networking (NAT + Bridge) | Starts the NAT networking group and the VMware Bridge Service. |
| `R` | Restart everything (NAT default) | Runs the stop-all sequence, waits, and starts Core, NAT networking, and USB support again. The same VM and USB safeguards apply during the stop sequence. |
| `M` | Miscellaneous | Opens the advanced configuration and maintenance menu. |
| `0` | Exit | Closes the manager. |

### Common configurations

| VM workload | Main-menu actions |
|---|---|
| Offline VM, no USB passthrough | Start Core (`1`) |
| VM using NAT networking, no USB | Start Core (`1`), then NAT networking (`3`) |
| VM using bridged networking only, no USB | Start Core (`1`), then Bridge only (`B`) |
| VM using NAT and bridged networking, no USB | Start Core (`1`), then NAT + Bridge (`N`) |
| VM using USB passthrough, no networking | Start Core (`1`), then USB (`5`) |
| VM using networking and USB | Start Core (`1`), then the required Networking and USB groups; or use Start everything (`7`) for Core + NAT + USB |

Networking and USB are independent. For an offline VM that does not use USB passthrough, there is no need to start either group.

## Safety checks

The manager includes two checks before stopping selected components.

### Running VM protection

Before stopping Core, the script checks for `vmware-vmx.exe` using `tasklist`.

- If no `vmware-vmx.exe` process is found, the Core stop operation proceeds.
- If a `vmware-vmx.exe` process is found, the Core components are not stopped.

The same check is used by **Stop everything** before it attempts to stop Core.

### USB-in-use protection

Before stopping USB support, the script queries the `vmusb` driver service.

- If `vmusb` is running, the manager treats that as an indication that a USB device may be connected to a VM and skips stopping USB support.
- Disconnect the USB device from the guest before trying again.

This is a service-state check, not a detailed inventory of every USB device.

### Networking is intentionally on demand

Networking is not protected by the running-VM check. The manager allows Networking to be stopped independently because some VMs are intentionally offline. Before selecting **Stop VMware networking** or **Stop everything**, make sure no running VM depends on NAT or bridged networking.

## Services and drivers managed

The current build manages the following components:

| Group | Service name | Display name |
|---|---|---|
| Core | `vmx86` | VMware VMX86 driver |
| Core | `VMAuthdService` | VMware Authorization Service |
| Networking | `VMnetuserif` | VMware Network Adapter UI |
| Networking | `VMnetDHCP` | VMware DHCP Service |
| Networking | `VMware NAT Service` | VMware NAT Service |
| Networking | `VMnetBridge` | VMware Bridge Service |
| USB | `hcmon` | VMware USB monitor driver |
| USB | `VMUSBArbService` | VMware USB Arbitration Service |

This build does not manage host-side VMCI or vSockets entries. Those components are not included in its start/stop, status, or driver-startup routines.

## Miscellaneous: advanced configuration

The Miscellaneous menu contains options that are normally configured occasionally rather than used during every VM launch.

### 1. Driver startup options

This submenu provides:

- **Show current startup status** — displays each managed service/driver and its current Windows startup type.
- **Set driver startup to Manual** — writes `Start = 3` (`REG_DWORD`) for the eight components listed below.
- **Restore driver default startup settings** — writes `Start = 2` (`REG_DWORD`) for those same components.

The manager writes the `Start` value directly under:

`HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\<service-name>`

The eight entries covered are:

- `VMAuthdService`
- `vmx86`
- `VMnetuserif`
- `VMnetDHCP`
- `VMware NAT Service`
- `VMnetBridge`
- `hcmon`
- `VMUSBArbService`

Windows startup-type values relevant to this feature:

| `Start` value | Meaning |
|---:|---|
| `0` | Boot start |
| `1` | System start |
| `2` | Automatic start |
| `3` | Manual / demand start |
| `4` | Disabled |

In this build, **Manual** sets all eight entries to `3`, while **Restore defaults** sets all eight to `2`. These actions change startup configuration; they do not themselves start or stop the services immediately.

### 2. Logs

The Logs submenu offers **Show logs status**, **Enable logs**, and **Disable logs**. The settings are stored in the VMware Workstation configuration file, the USB Arbitration configuration file, or the registry.

| Log or component | Setting changed by the manager | Disable Logs action | Enable Logs action |
|---|---|---|---|
| Virtual machine logging | `logging = "FALSE"` in Workstation `config.ini` | Adds the setting. | Removes the setting. |
| VMware UI logging | `log.fileLevel = "NONE"` in Workstation `config.ini` | Adds the setting. | Removes the setting. |
| MKS sandbox logging (`mksSandbox.log`) | `mks.sandbox.log.disableSandboxLogging = "TRUE"` in Workstation `config.ini` | Adds the setting. | Removes the setting. |
| VMware installer log (`vminst.log`) | `HKLM\SOFTWARE\VMware, Inc.\LogLevel` (`REG_DWORD`) | Sets the value to `0`. | Deletes the `LogLevel` value. |
| VMnetDHCP logging marker | `HKLM\SYSTEM\ControlSet001\Services\VMnetDHCP\Parameters\LogLevel` (`REG_DWORD`) | Sets the value to `0`. | Deletes the `LogLevel` value. |
| VMware USB Arbitration logging | `usbarb.log.fileName = NUL` in the USB Arbitration `config.ini` | Creates the file if necessary and adds the setting. | Removes only this line; the file and any other settings are preserved. |

Configuration file locations:

- Workstation: `%ProgramData%\VMware\VMware Workstation\config.ini`
- USB Arbitration: `%ProgramData%\VMware\VMware USB Arbitration Service\config.ini`

For the registry values, the manager interprets a missing `vminst.log` `LogLevel` value as the default/enabled state, and `0` as disabled. For VMnetDHCP, the manager reports a missing value as **DEFAULT** and reports `0` as the marker it sets when disabling logs. The exact effect of the VMnetDHCP value is not otherwise asserted by this script.

The **Enable logs** action removes only the settings managed by this feature. In particular, it does not delete the entire USB Arbitration `config.ini` file.

### 3. Memfile

Memfile is controlled in the Workstation `config.ini` file using:

`mainMem.useNamedFile = "FALSE"`

- **Show Memfile status:** reports Memfile as disabled when the setting is present with `FALSE`; otherwise it reports it as enabled.
- **Disable Memfile:** adds the setting if it is not already present.
- **Enable Memfile:** removes the `mainMem.useNamedFile` entry, preserving other configuration lines.

### 4. Scoreboard

Scoreboard is controlled in the Workstation `config.ini` file using:

`vmx.scoreboard.enabled = "FALSE"`

- **Show Scoreboard status:** reports Scoreboard as disabled when the setting is present with `FALSE`; otherwise it reports it as enabled.
- **Disable Scoreboard:** adds the setting if it is not already present.
- **Enable Scoreboard:** removes the `vmx.scoreboard.enabled` entry, preserving other configuration lines.

### 5. Network adapters

The Network Adapters submenu manages the two VMware virtual network adapters together:

| Adapter | Device instance ID |
|---|---|
| VMnet1 — VMware Virtual Ethernet Adapter | `ROOT\VMWARE\0000` |
| VMnet8 — VMware Virtual Ethernet Adapter | `ROOT\VMWARE\0001` |

The submenu can show each adapter's state, disable both adapters, or enable both adapters. Device state changes are performed with Windows `pnputil`.

Disabling the adapters is separate from stopping VMware networking services. If you need NAT or bridged networking, make sure the required virtual adapters and VMware networking components are enabled.

## Requirements and implementation notes

- Windows with VMware Workstation installed.
- Administrator privileges. The script checks elevation and requests UAC elevation when necessary.
- Windows `pnputil.exe` must be available. The script checks for it at startup because Network Adapters management depends on it.
- The script also uses standard Windows utilities including `sc.exe`, `reg.exe`, `tasklist.exe`, `findstr.exe`, and PowerShell for elevation.

### General notes

- A component reported as **MISSING** is not registered under the expected service name on that Windows installation; the manager skips that component rather than creating it.
- Startup type and current running state are different. A service can be configured as Manual while currently running, or Automatic while currently stopped.
- The manager controls the host installation. It does not uninstall VMware components or alter drivers installed inside guest operating systems.
- This utility changes Windows service/driver configuration, registry values, VMware configuration files, and virtual network adapter states. Keep a backup of important configuration files before using advanced options.

## Design principle

**Start only what the current VM workload needs.** Core operation, networking, and USB passthrough are separate so that optional components can remain stopped until required.

## Version compatibility

This Service Manager is designed **exclusively for VMware Workstation 26H2 (version 26.5)**. It is not intended for earlier Workstation releases or other versions without modification.

Some VMware services and drivers managed by older releases have been deprecated or removed in Workstation 26H2. As a result, the service names, driver availability, and startup configuration expected by this manager are specific to this release. Using it with another Workstation version may produce missing-component messages or incorrect results.

