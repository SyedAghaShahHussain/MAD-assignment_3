import 'package:flutter/material.dart';

void main() => runApp(MyApp());

enum DeviceType { Light, Fan, AC, Camera }

class Device {
  String id;
  String name;
  DeviceType type;
  String room;
  bool isOn;
  double level;

  Device({
    required this.id,
    required this.name,
    required this.type,
    required this.room,
    this.isOn = false,
    this.level = 100,
  });

  String get statusText => isOn ? "ON" : "OFF";
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // 🔥 CardTheme removed (no error possible)
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Colors.grey[200],
      ),

      home: DashboardScreen(),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Device> devices = [
    Device(id: "1", name: "Living Room Light", type: DeviceType.Light, room: "Living Room", isOn: true, level: 80),
    Device(id: "2", name: "Bedroom Fan", type: DeviceType.Fan, room: "Bedroom", isOn: false, level: 40),
    Device(id: "3", name: "Hall AC", type: DeviceType.AC, room: "Hall", isOn: true, level: 22),
    Device(id: "4", name: "Door Camera", type: DeviceType.Camera, room: "Entrance", isOn: true),
  ];

  void toggleDevice(Device d) {
    setState(() => d.isOn = !d.isOn);
  }

  void updateDeviceLevel(Device d, double level) {
    setState(() => d.level = level);
  }

  void addDevice(Device d) {
    setState(() => devices.add(d));
  }

  Icon deviceIcon(DeviceType t) {
    switch (t) {
      case DeviceType.Light: return Icon(Icons.lightbulb_outline);
      case DeviceType.Fan: return Icon(Icons.toys);
      case DeviceType.AC: return Icon(Icons.ac_unit);
      case DeviceType.Camera: return Icon(Icons.videocam_outlined);
    }
  }

  int gridCount(double width) {
    if (width > 900) return 4;
    if (width > 600) return 3;
    if (width > 400) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(title: Text("Smart Home Dashboard")),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Devices", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text("${devices.where((e) => e.isOn).length} ON / ${devices.length}"),
              ],
            ),
          ),

          Expanded(
            child: GridView.builder(
              itemCount: devices.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: gridCount(width),
                childAspectRatio: 1.05,
              ),
              itemBuilder: (context, index) {
                final d = devices[index];
                return DeviceCard(
                  device: d,
                  icon: deviceIcon(d.type),
                  onToggle: () => toggleDevice(d),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DeviceDetailsScreen(
                          device: d,
                          onLevelChanged: (v) => updateDeviceLevel(d, v),
                          onToggle: () => toggleDevice(d),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () async {
          final newDevice = await showDialog<Device>(
            context: context,
            builder: (_) => AddDeviceDialog(),
          );
          if (newDevice != null) addDevice(newDevice);
        },
      ),
    );
  }
}

class DeviceCard extends StatelessWidget {
  final Device device;
  final Widget icon;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  DeviceCard({required this.device, required this.icon, required this.onToggle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,

      child: Card(
        elevation: 4,

        child: Padding(
          padding: const EdgeInsets.all(12),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.indigo.withOpacity(0.15),
                    child: icon,
                  ),
                  Switch(value: device.isOn, onChanged: (_) => onToggle()),
                ],
              ),

              SizedBox(height: 10),
              Text(device.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(height: 5),
              Text("${device.room} • ${device.type.toString().split('.').last}", style: TextStyle(fontSize: 13)),
              Spacer(),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Status: ${device.statusText}",
                    style: TextStyle(color: device.isOn ? Colors.green : Colors.red),
                  ),
                  if (device.type == DeviceType.Light || device.type == DeviceType.Fan)
                    Text("${device.level.round()}%"),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}

class DeviceDetailsScreen extends StatefulWidget {
  final Device device;
  final ValueChanged<double> onLevelChanged;
  final VoidCallback onToggle;

  DeviceDetailsScreen({required this.device, required this.onLevelChanged, required this.onToggle});

  @override
  State<DeviceDetailsScreen> createState() => _DeviceDetailsScreenState();
}

class _DeviceDetailsScreenState extends State<DeviceDetailsScreen> {
  late double level;
  late bool power;

  @override
  void initState() {
    level = widget.device.level;
    power = widget.device.isOn;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.device;

    return Scaffold(
      appBar: AppBar(title: Text(d.name)),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            Icon(Icons.electric_bolt, size: 80),

            SizedBox(height: 20),
            Text("Room: ${d.room}", style: TextStyle(fontSize: 18)),

            SizedBox(height: 20),
            SwitchListTile(
              title: Text("Power: ${power ? 'ON' : 'OFF'}"),
              value: power,
              onChanged: (v) {
                setState(() => power = v);
                widget.onToggle();
              },
            ),

            SizedBox(height: 20),

            if (d.type != DeviceType.Camera)
              Slider(
                value: level,
                min: d.type == DeviceType.AC ? 16 : 0,
                max: d.type == DeviceType.AC ? 30 : 100,
                onChanged: (v) {
                  setState(() => level = v);
                  widget.onLevelChanged(v);
                },
              ),

            Spacer(),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Back"),
            )
          ],
        ),
      ),
    );
  }
}

class AddDeviceDialog extends StatefulWidget {
  @override
  State<AddDeviceDialog> createState() => _AddDeviceDialogState();
}

class _AddDeviceDialogState extends State<AddDeviceDialog> {
  final form = GlobalKey<FormState>();
  String name = "";
  String room = "";
  DeviceType type = DeviceType.Light;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("Add Device"),

      content: Form(
        key: form,

        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              decoration: InputDecoration(labelText: "Device Name"),
              validator: (v) => v!.isEmpty ? "Enter name" : null,
              onSaved: (v) => name = v!,
            ),

            SizedBox(height: 10),

            DropdownButtonFormField<DeviceType>(
              value: type,
              items: DeviceType.values
                  .map((t) => DropdownMenuItem(
                value: t,
                child: Text(t.toString().split('.').last),
              )).toList(),
              onChanged: (v) => type = v!,
            ),

            TextFormField(
              decoration: InputDecoration(labelText: "Room"),
              validator: (v) => v!.isEmpty ? "Enter room" : null,
              onSaved: (v) => room = v!,
            ),
          ],
        ),
      ),

      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
        ElevatedButton(
          child: Text("Add"),
          onPressed: () {
            if (form.currentState!.validate()) {
              form.currentState!.save();
              Navigator.pop(
                context,
                Device(
                  id: DateTime.now().toString(),
                  name: name,
                  room: room,
                  type: type,
                  isOn: false,
                  level: type == DeviceType.AC ? 22 : 100,
                ),
              );
            }
          },
        ),
      ],
    );
  }
}
