import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart'
    as thermal;
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import '../../domain/repositories/printer_repository.dart';
import '../../../orders/domain/entities/order_entity.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/bluetooth_device.dart';

/// Implementación de PrinterRepository usando print_bluetooth_thermal
/// Compatible con Gradle 8.6+ y Android 10+
///
/// **¿Por qué usamos dos paquetes?**
/// - `print_bluetooth_thermal`: Maneja la conexión Bluetooth con la impresora
/// - `esc_pos_utils_plus`: Genera los comandos ESC/POS para formatear el ticket
///
/// **Arquitectura:**
/// Esta clase es parte de la capa de datos (Data Layer) y es la implementación
/// concreta del contrato PrinterRepository definido en la capa de dominio.
class BluetoothPrinterRepository implements PrinterRepository {
  @override
  Future<List<BluetoothDevice>> getPairedDevices() async {
    // Obtiene una lista de dispositivos Bluetooth que ya han sido vinculados con el teléfono
    try {
      // Intentar obtener dispositivos pareados
      final devices = await thermal.PrintBluetoothThermal.pairedBluetooths;

      return devices.map((device) {
        return BluetoothDevice(name: device.name, address: device.macAdress);
      }).toList();
    } catch (e) {
      // Si falla (sin permisos o error), devolver lista vacía
      print('Error al buscar dispositivos: $e');
      return [];
    }
  }

  @override
  Future<bool> connect(BluetoothDevice device) async {
    try {
      // Intenta establecer conexión y devuelve bool según el resultado
      final result = await thermal.PrintBluetoothThermal.connect(
        macPrinterAddress: device.address,
      );
      return result;
    } catch (e) {
      print('Error al conectar: $e');
      return false;
    }
  }

  @override
  Future<void> disconnect() async {
    // Cierra la conexión activa con la impresora para liberar el recurso
    try {
      await thermal.PrintBluetoothThermal.disconnect;
    } catch (e) {
      print('Error al desconectar: $e');
    }
  }

  @override
  Future<bool> isConnected() async {
    // Consulta si existe una conexión activa con alguna impresora y retorna true/false
    try {
      return await thermal.PrintBluetoothThermal.connectionStatus;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<void> printTicket(OrderEntity order) async {
    // Genera los comandos ESC/POS para el ticket de la orden y los envía a la impresora
    final connected = await isConnected();
    if (!connected) {
      throw Exception('Impresora no conectada');
    }

    try {
      // **Paso 1: Cargar el perfil de capacidades de la impresora**
      // Esto determina qué comandos ESC/POS soporta nuestra impresora
      final profile = await CapabilityProfile.load();

      // **Paso 2: Crear el generador de comandos ESC/POS**
      // PaperSize.mm80 es el tamaño de papel más común (80mm de ancho)
      final generator = Generator(PaperSize.mm80, profile);
      List<int> bytes = [];

      // **HEADER - Nombre del restaurante**
      // Usamos PosTextSize.size2 para texto grande (200%)
      // PosAlign.center para centrar el texto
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

      // feed() agrega líneas vacías
      bytes += generator.feed(1);

      // **DATOS DE LA ORDEN**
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

      // **ITEMS DE LA ORDEN**
      // Usamos row() para crear una tabla con columnas alineadas
      for (var item in order.items) {
        // Línea 1: Cantidad y nombre del producto
        bytes += generator.row([
          PosColumn(
            text: '${item.quantity}x',
            width: 2,
            styles: PosStyles(align: PosAlign.left),
          ),
          PosColumn(
            text: item.name,
            width: 10,
            styles: PosStyles(align: PosAlign.left),
          ),
        ]);

        // Línea 2: Precio (alineado a la derecha)
        bytes += generator.text(
          'S/ ${(item.price * item.quantity).toStringAsFixed(2)}',
          styles: PosStyles(align: PosAlign.right),
        );
      }

      bytes += generator.text(
        '--------------------------------',
        styles: PosStyles(align: PosAlign.center),
      );

      // **TOTAL**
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

      // Agregar 3 líneas vacías al final
      bytes += generator.feed(3);

      // cut() genera el comando para cortar el papel
      bytes += generator.cut();

      // **Paso 3: Enviar los bytes a la impresora Bluetooth**
      // writeBytes() es el método de print_bluetooth_thermal que envía
      // los comandos ESC/POS generados a la impresora conectada
      await thermal.PrintBluetoothThermal.writeBytes(bytes);
    } catch (e) {
      throw Exception('Error al imprimir: $e');
    }
  }

  @override
  Future<void> printTestTicket() async {
    // Genera un ticket sencillo de prueba con fecha y hora para verificar el funcionamiento
    final connected = await isConnected();
    if (!connected) {
      throw Exception('Impresora no conectada');
    }

    try {
      // Cargar perfil y crear generador
      final profile = await CapabilityProfile.load();
      final generator = Generator(PaperSize.mm80, profile);
      List<int> bytes = [];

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

      bytes += generator.text(
        DateFormat('dd/MM/yyyy HH:mm:ss').format(DateTime.now()),
        styles: PosStyles(align: PosAlign.center),
      );

      bytes += generator.text(
        '================================',
        styles: PosStyles(align: PosAlign.center),
      );

      bytes += generator.feed(3);
      bytes += generator.cut();

      await thermal.PrintBluetoothThermal.writeBytes(bytes);
    } catch (e) {
      throw Exception('Error al imprimir prueba: $e');
    }
  }
}
