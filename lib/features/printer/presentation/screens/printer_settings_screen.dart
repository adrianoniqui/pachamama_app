import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/repositories/printer_repository.dart';
import '../../data/repositories/bluetooth_printer_repository.dart';
import '../../domain/entities/bluetooth_device.dart';

/// Pantalla para configurar y conectar la impresora Bluetooth
class PrinterSettingsScreen extends StatefulWidget {
  const PrinterSettingsScreen({super.key});

  @override
  State<PrinterSettingsScreen> createState() => _PrinterSettingsScreenState();
}

class _PrinterSettingsScreenState extends State<PrinterSettingsScreen> {
  final PrinterRepository _printerRepo = BluetoothPrinterRepository();

  List<BluetoothDevice> _devices = [];
  BluetoothDevice? _connectedDevice;
  bool _isLoading = false;
  bool _isConnected = false;

  @override
  void initState() {
    super.initState();
    _checkConnection();
    _loadDevices();
  }

  Future<void> _checkConnection() async {
    final connected = await _printerRepo.isConnected();
    setState(() {
      _isConnected = connected;
    });
  }

  Future<void> _loadDevices() async {
    setState(() => _isLoading = true);

    try {
      // Solicitar permisos de Bluetooth para Android 12+
      final bluetoothScan = await Permission.bluetoothScan.request();
      final bluetoothConnect = await Permission.bluetoothConnect.request();

      if (!bluetoothScan.isGranted || !bluetoothConnect.isGranted) {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Se necesitan permisos de Bluetooth para buscar dispositivos',
              ),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 4),
            ),
          );
        }
        return;
      }

      // Ahora sí buscar dispositivos
      final devices = await _printerRepo.getPairedDevices();
      setState(() {
        _devices = devices;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _connectToDevice(BluetoothDevice device) async {
    setState(() => _isLoading = true);
    try {
      final success = await _printerRepo.connect(device);
      if (success) {
        setState(() {
          _connectedDevice = device;
          _isConnected = true;
          _isLoading = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Conectado exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No se pudo conectar'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _disconnect() async {
    try {
      await _printerRepo.disconnect();
      setState(() {
        _connectedDevice = null;
        _isConnected = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Desconectado')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _printTest() async {
    try {
      await _printerRepo.printTestTicket();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ticket de prueba impreso'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurar Impresora'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadDevices),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Status actual
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  color: _isConnected
                      ? Colors.green.withOpacity(0.2)
                      : Colors.red.withOpacity(0.2),
                  child: Row(
                    children: [
                      Icon(
                        _isConnected ? Icons.check_circle : Icons.cancel,
                        color: _isConnected ? Colors.green : Colors.red,
                        size: 40,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isConnected ? 'Conectado' : 'Desconectado',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: _isConnected ? Colors.green : Colors.red,
                              ),
                            ),
                            if (_connectedDevice != null)
                              Text(
                                _connectedDevice!.name,
                                style: const TextStyle(fontSize: 14),
                              ),
                          ],
                        ),
                      ),
                      if (_isConnected)
                        ElevatedButton.icon(
                          onPressed: _printTest,
                          icon: const Icon(Icons.print),
                          label: const Text('Prueba'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.jordyBlue,
                          ),
                        ),
                    ],
                  ),
                ),

                // Lista de dispositivos
                Expanded(
                  child: _devices.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.bluetooth_disabled,
                                size: 80,
                                color: Colors.white24,
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'No se encontraron dispositivos pareados',
                                style: TextStyle(color: Colors.white54),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: _loadDevices,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Buscar dispositivos'),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _devices.length,
                          itemBuilder: (context, index) {
                            final device = _devices[index];
                            final isConnected =
                                _connectedDevice?.address == device.address;

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: Icon(
                                  isConnected
                                      ? Icons.bluetooth_connected
                                      : Icons.bluetooth,
                                  color: isConnected
                                      ? Colors.green
                                      : AppTheme.jordyBlue,
                                  size: 32,
                                ),
                                title: Text(
                                  device.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(device.address),
                                trailing: isConnected
                                    ? IconButton(
                                        icon: const Icon(
                                          Icons.close,
                                          color: Colors.red,
                                        ),
                                        onPressed: _disconnect,
                                      )
                                    : ElevatedButton(
                                        onPressed: () =>
                                            _connectToDevice(device),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppTheme.jordyBlue,
                                        ),
                                        child: const Text('Conectar'),
                                      ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
