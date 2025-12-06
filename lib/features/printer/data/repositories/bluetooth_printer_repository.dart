import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import '../../domain/repositories/printer_repository.dart';
import '../../../orders/domain/entities/order_entity.dart';
import 'package:intl/intl.dart';

/// Implementación de PrinterRepository usando print_bluetooth_thermal
/// Compatible con Gradle 8.6+ y Android 10+
class BluetoothPrinterRepository implements PrinterRepository {
  @override
  Future<List<BluetoothDevice>> getPairedDevices() async {
    try {
      final List<BluetoothInfo> devices =
          await PrintBluetoothThermal.pairedBluetooths;

      return devices.map((device) {
        return BluetoothDevice(name: device.name, address: device.macAdress);
      }).toList();
    } catch (e) {
      throw Exception('Error al buscar dispositivos: $e');
    }
  }

  @override
  Future<bool> connect(BluetoothDevice device) async {
    try {
      final result = await PrintBluetoothThermal.connect(
        macPrinterAddress: device.address,
      );
      return result;
    } catch (e) {
      throw Exception('Error al conectar: $e');
    }
  }

  @override
  Future<void> disconnect() async {
    try {
      await PrintBluetoothThermal.disconnect;
    } catch (e) {
      throw Exception('Error al desconectar: $e');
    }
  }

  @override
  Future<bool> isConnected() async {
    try {
      return await PrintBluetoothThermal.connectionStatus;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<void> printTicket(OrderEntity order) async {
    final connected = await isConnected();
    if (!connected) {
      throw Exception('Impresora no conectada');
    }

    try {
      // Crear el generador de comandos ESC/POS
      // CapabilityProfile.load() carga el perfil de capacidades de la impresora
      // PaperSize.mm58 indica que usamos papel de 58mm de ancho
      final profile = await CapabilityProfile.load();
      final generator = Generator(PaperSize.mm58, profile);
      List<int> bytes = [];

      // Resetear la impresora para limpiar cualquier formato previo
      bytes += generator.reset();

      // Header - Centro, Negrita, Tamaño Grande
      bytes += generator.text(
        'PACHAMAMA',
        styles: PosStyles(
          align: PosAlign.center,
          height: PosTextSize.size2,
          width: PosTextSize.size2,
          bold: true,
        ),
      );

      bytes += generator.text(
        'CHICHARRONERIA',
        styles: PosStyles(align: PosAlign.center, bold: true),
      );

      bytes += generator.text(
        '================================',
        styles: PosStyles(align: PosAlign.center),
      );

      bytes += generator.feed(1); // Línea en blanco

      // Datos de la orden - Alineación a la izquierda
      bytes += generator.text(
        'Mesa: ${order.tableNumber}',
        styles: PosStyles(align: PosAlign.left),
      );

      bytes += generator.text(
        'Orden: #${order.id.substring(0, 8)}',
        styles: PosStyles(align: PosAlign.left),
      );

      bytes += generator.text(
        'Fecha: ${DateFormat('dd/MM/yyyy HH:mm').format(order.createdAt)}',
        styles: PosStyles(align: PosAlign.left),
      );

      bytes += generator.text(
        '--------------------------------',
        styles: PosStyles(align: PosAlign.center),
      );

      // Lista de items de la orden
      for (var item in order.items) {
        // Nombre del producto y cantidad
        bytes += generator.text(
          '${item.quantity}x ${item.name}',
          styles: PosStyles(align: PosAlign.left),
        );

        // Precio del item (precio unitario * cantidad)
        bytes += generator.text(
          'S/ ${(item.price * item.quantity).toStringAsFixed(2)}',
          styles: PosStyles(align: PosAlign.right),
        );
      }

      bytes += generator.text(
        '--------------------------------',
        styles: PosStyles(align: PosAlign.center),
      );

      // Total de la orden - Texto en negrita y grande
      bytes += generator.text(
        'TOTAL:',
        styles: PosStyles(align: PosAlign.left, bold: true),
      );

      bytes += generator.text(
        'S/ ${order.total.toStringAsFixed(2)}',
        styles: PosStyles(
          align: PosAlign.right,
          height: PosTextSize.size2,
          width: PosTextSize.size2,
          bold: true,
        ),
      );

      bytes += generator.text(
        '================================',
        styles: PosStyles(align: PosAlign.center),
      );

      bytes += generator.text(
        'Gracias por su compra',
        styles: PosStyles(align: PosAlign.center, bold: true),
      );

      // Agregar líneas en blanco al final antes de cortar
      bytes += generator.feed(3);

      // Enviar todos los bytes a la impresora Bluetooth
      await PrintBluetoothThermal.writeBytes(bytes);
    } catch (e) {
      throw Exception('Error al imprimir: $e');
    }
  }

  @override
  Future<void> printTestTicket() async {
    final connected = await isConnected();
    if (!connected) {
      throw Exception('Impresora no conectada');
    }

    try {
      // Crear el generador de comandos ESC/POS
      final profile = await CapabilityProfile.load();
      final generator = Generator(PaperSize.mm58, profile);
      List<int> bytes = [];

      // Resetear la impresora
      bytes += generator.reset();

      // Título del ticket de prueba
      bytes += generator.text(
        'PACHAMAMA POS',
        styles: PosStyles(
          align: PosAlign.center,
          height: PosTextSize.size2,
          width: PosTextSize.size2,
          bold: true,
        ),
      );

      bytes += generator.feed(1);

      bytes += generator.text(
        'Ticket de Prueba',
        styles: PosStyles(align: PosAlign.center, bold: true),
      );

      bytes += generator.text(
        '================================',
        styles: PosStyles(align: PosAlign.center),
      );

      bytes += generator.text(
        'Impresora configurada correctamente',
        styles: PosStyles(align: PosAlign.center),
      );

      bytes += generator.feed(1);

      // Fecha y hora actual
      bytes += generator.text(
        DateFormat('dd/MM/yyyy HH:mm:ss').format(DateTime.now()),
        styles: PosStyles(align: PosAlign.center),
      );

      bytes += generator.text(
        '================================',
        styles: PosStyles(align: PosAlign.center),
      );

      bytes += generator.feed(3);

      // Enviar a la impresora
      await PrintBluetoothThermal.writeBytes(bytes);
    } catch (e) {
      throw Exception('Error al imprimir prueba: $e');
    }
  }
}
