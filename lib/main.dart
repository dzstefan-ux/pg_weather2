import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  void dispose() {
    refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Macedonia PG Station',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const StationListPage(),
    );
  }
}

class StationData {
  final String name;
  final double temp;
  final double wind;
  final double gust;
  final int direction;
  final int humidity;
  final double pressure;

  StationData({
    required this.name,
    required this.temp,
    required this.wind,
    required this.gust,
    required this.direction,
    required this.humidity,
    required this.pressure,
  });
}

class StationListPage extends StatefulWidget {
  const StationListPage({super.key});

  @override
  State<StationListPage> createState() =>
      _StationListPageState();
}

class _StationListPageState
    extends State<StationListPage> {

  final apiKey =
      "f50cdad8fb844b508cdad8fb849b5081";

  final Map<String, String> stationIds = {
    "Mala Cuka": "IBITOL1",
    "Tomoros": "IRESEN21",
  };

  List<StationData> stations = [];

  Timer? refreshTimer;

  @override
  void initState() {
    super.initState();

    fetchStations();

    refreshTimer = Timer.periodic(
      const Duration(seconds: 20),
      (_) {
        fetchStations();
      },
    );
  }

  Future<void> fetchStations() async {

    List<StationData> loaded = [];

    for (var entry in stationIds.entries) {

      final url =
          "https://api.weather.com/v2/pws/observations/current?"
          "stationId=${entry.value}"
          "&format=json"
          "&units=m"
          "&apiKey=$apiKey";

      try {

        final response =
            await http.get(Uri.parse(url));

        if (response.statusCode == 200) {

          final data =
              jsonDecode(response.body);

          if (data["observations"] == null ||
              data["observations"].isEmpty) {
            continue;
          }

          final obs =
              data["observations"][0];

          final metric = obs["metric"];

          loaded.add(
            StationData(
              name: entry.key,

              temp: (
                metric["temp"] ??
                metric["tempAvg"] ??
                0
              ).toDouble(),

              wind: (
  (metric["windSpeed"] ?? 0).toDouble() / 3.6
),

gust: (
  (metric["windGust"] ?? 0).toDouble() / 3.6
),

              direction: (
                obs["winddir"] ??
                0
              ).toInt(),

              humidity: (
                obs["humidity"] ??
                0
              ).toInt(),

              pressure: (
                metric["pressure"] ??
                0
              ).toDouble(),
            ),
          );
        }

      } catch (e) {
        debugPrint("Error: $e");
      }
    }

    setState(() {
      stations = loaded;
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.grey.shade200,

      appBar: AppBar(
        title:
            const Text("Macedonia PG Station"),

        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),

      body: RefreshIndicator(

        onRefresh: fetchStations,

        child: Column(
          children: [

            Expanded(
              child: ListView.builder(

                itemCount: stations.length,

                itemBuilder:
                    (context, index) {

                  final s =
                      stations[index];

                  return InkWell(

                    onTap: () {

                      Navigator.push(
                        context,

                        MaterialPageRoute(
                          builder: (_) =>
                              DetailPage(
                                station: s,
                              ),
                        ),
                      );
                    },

                    child: Container(

                      height: 95,

                      decoration: BoxDecoration(
                        color: Colors.white,

                        border: Border(
                          bottom: BorderSide(
                            color: Colors
                                .grey
                                .shade300,
                          ),
                        ),
                      ),

                      child: Row(
                        children: [

                          const SizedBox(
                              width: 18),

                          Icon(
                            Icons.air,
                            size: 42,
                            color: Colors
                                .grey
                                .shade500,
                          ),

                          const SizedBox(
                              width: 18),

                          Expanded(
                            child: Text(
                              s.name,

                              style:
                                  const TextStyle(
                                fontSize: 18,
                                color:
                                    Colors.black,
                              ),
                            ),
                          ),

                          Text(
                            "${s.temp.toStringAsFixed(1)} °C",

                            style:
                                const TextStyle(
                              fontSize: 18,
                              color:
                                  Colors.black,
                            ),
                          ),

                          const SizedBox(
                              width: 20),

                          Transform.rotate(
                            angle:
                                (s.direction +
                                        180) *
                                    math.pi /
                                    180,

                            child: const Icon(
                              Icons.navigation,
                              size: 34,
                              color:
                                  Colors.black,
                            ),
                          ),

                          const SizedBox(
                              width: 8),

                          Padding(
                            padding:
                                const EdgeInsets.only(
                              right: 18,
                            ),

                            child: Text(
                              "${s.wind.toStringAsFixed(1)} m/s",

                              style:
                                  TextStyle(
                                color:
                                    s.wind > 7
                                        ? Colors.red
                                        : Colors.green,

                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const Padding(
              padding: EdgeInsets.only(
                top: 10,
                bottom: 20,
              ),

              child: Text(
                'Created by Pece App Developer',

                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                  fontStyle:
                      FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DetailPage extends StatelessWidget {

  final StationData station;

  const DetailPage({
    super.key,
    required this.station,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
          Colors.grey.shade200,

      appBar: AppBar(

        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,

        title: Text(station.name),
      ),

      body: SingleChildScrollView(

        child: Column(
          children: [

            const SizedBox(height: 25),

            SizedBox(
              height: 320,

              child: Center(
                child: Stack(

                  alignment:
                      Alignment.center,

                  children: [

                    Container(
                      width: 260,
                      height: 260,

                      decoration:
                          BoxDecoration(
                        shape:
                            BoxShape.circle,

                        border: Border.all(
                          color:
                              Colors.black87,

                          width: 12,
                        ),
                      ),
                    ),

                    Positioned(
                      top: 8,

                      child: Text(
                        "N",

                        style: TextStyle(
                          fontSize: 24,
                          color: Colors
                              .grey
                              .shade700,
                        ),
                      ),
                    ),

                    Positioned(
                      bottom: 8,

                      child: Text(
                        "S",

                        style: TextStyle(
                          fontSize: 24,
                          color: Colors
                              .grey
                              .shade700,
                        ),
                      ),
                    ),

                    Positioned(
                      left: 8,

                      child: Text(
                        "W",

                        style: TextStyle(
                          fontSize: 24,
                          color: Colors
                              .grey
                              .shade700,
                        ),
                      ),
                    ),

                    Positioned(
                      right: 8,

                      child: Text(
                        "E",

                        style: TextStyle(
                          fontSize: 24,
                          color: Colors
                              .grey
                              .shade700,
                        ),
                      ),
                    ),

                    Transform.rotate(

                      angle:
                          station.direction *
                              math.pi /
                              180,

                      child:
                          Transform.translate(

                        offset:
                            const Offset(
                          0,
                          -115,
                        ),

                        child:
                            Transform.rotate(

                          angle: math.pi,

                          child: const Icon(
                            Icons.navigation,
                            size: 50,
                            color:
                                Colors.cyan,
                          ),
                        ),
                      ),
                    ),

                    Column(

                      mainAxisAlignment:
                          MainAxisAlignment
                              .center,

                      children: [

                        Text(
                          station.wind
                              .toStringAsFixed(
                                  1),

                          style:
                              const TextStyle(
                            fontSize: 52,
                            color:
                                Colors.green,
                          ),
                        ),

                        const Text(
                          "m/s",

                          style: TextStyle(
                            fontSize: 24,
                            color:
                                Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            Container(

              color:
                  Colors.grey.shade900,

              padding:
                  const EdgeInsets.symmetric(
                vertical: 22,
              ),

              child: Row(
                children: [

                  infoTile(
                    "WIND",
                    "${station.wind.toStringAsFixed(1)} m/s",
                  ),

                  infoTile(
                    "GUST",
                    "${station.gust.toStringAsFixed(1)} m/s",
                  ),

                  infoTile(
                    "DIR",
                    "${station.direction}°",
                  ),

                  infoTile(
                    "TEMP",
                    "${station.temp.toStringAsFixed(1)}°C",
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            infoRow(
              "Humidity",
              "${station.humidity}%",
            ),

            infoRow(
              "Pressure",
              "${station.pressure.toStringAsFixed(1)} hPa",
            ),

            const SizedBox(height: 25),

            const Center(
              child: Text(
                'Created by Pece App Developer',

                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  fontStyle:
                      FontStyle.italic,
                ),
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }

  Widget infoTile(
      String title,
      String value,
      ) {

    return Expanded(
      child: Column(
        children: [

          Text(
            title,

            style: const TextStyle(
              color: Colors.white70,
              fontSize: 15,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            value,

            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget infoRow(
      String title,
      String value,
      ) {

    return Container(

      color: Colors.white,

      padding:
          const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 18,
      ),

      child: Row(
        children: [

          Text(
            title,

            style: TextStyle(
              fontSize: 22,
              color:
                  Colors.grey.shade700,
            ),
          ),

          const Spacer(),

          Text(
            value,

            style: TextStyle(
              fontSize: 22,
              color:
                  Colors.grey.shade900,
            ),
          ),
        ],
      ),
    );
  }
}