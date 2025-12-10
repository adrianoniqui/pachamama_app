/// Entidad que representa un dispositivo Bluetooth
///
/// **¿Por qué es una entidad?**
/// Porque es un objeto de negocio fundamental que representa
/// un concepto del dominio de la aplicación.
class BluetoothDevice {
  final String name;
  final String address;

  BluetoothDevice({required this.name, required this.address});
}
