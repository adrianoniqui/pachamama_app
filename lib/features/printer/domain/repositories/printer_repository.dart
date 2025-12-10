import '../entities/bluetooth_device.dart';
import '../../../orders/domain/entities/order_entity.dart';

/// Repository interface para operaciones de impresora
abstract class PrinterRepository {
  /// Buscar dispositivos Bluetooth pareados
  Future<List<BluetoothDevice>> getPairedDevices();

  /// Conectar con un dispositivo específico
  Future<bool> connect(BluetoothDevice device);

  /// Desconectar impresora
  Future<void> disconnect();

  /// Verificar si está conectado
  Future<bool> isConnected();

  /// Imprimir ticket de orden
  Future<void> printTicket(OrderEntity order);

  /// Imprimir ticket de prueba
  Future<void> printTestTicket();
}
