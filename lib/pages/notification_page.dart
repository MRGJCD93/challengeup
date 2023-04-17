import 'package:flutter/material.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:shared_preferences/shared_preferences.dart';

final pb = PocketBase(
    'https://4dee-2800-484-d382-84bc-9595-a4cf-5f6c-7997.ngrok-free.app');
const urlImg =
    'https://4dee-2800-484-d382-84bc-9595-a4cf-5f6c-7997.ngrok-free.app/api/files/';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  Future<dynamic> _initializeNotificationPageFuture() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var token = prefs.getString('SHARED_PASSWORD');
      var model = prefs.getString('SHARED_ID');
      pb.authStore.save(token.toString(), model);
      var notificationResult = await pb.collection('notificaciones').getList(
            page: 1,
            perPage: 50,
            sort: '-created',
          );
      return notificationResult.toJson();
    } catch (e) {
      var notificationResult = 'An error has occurred';
      return notificationResult;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black12,
        leading: const Icon(
          Icons.messenger_outline_outlined,
        ),
        title: const Text(
          'Notificaciones',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: SafeArea(
        child: FutureBuilder(
          future: _initializeNotificationPageFuture(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done &&
                snapshot.hasData) {
              if (snapshot.data.isEmpty ||
                  snapshot.data == 'An error has occurred' ||
                  snapshot.data['items'].length == 0) {
                return Container(
                  margin: const EdgeInsets.only(top: 10.0),
                  child: const Center(
                    child: Text(
                      "No data",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                );
              } else {
                var snaps = snapshot.data['items'];
                // print(snaps);
                return Container(
                  margin: const EdgeInsets.only(
                    top: 20.0,
                    left: 10.0,
                    right: 10.0,
                  ),
                  child: ListView.builder(
                    itemCount: snaps.length,
                    itemBuilder: (BuildContext context, int index) {
                      return Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.arrow_circle_right,
                                color: Colors.white),
                            trailing: const Text(
                              "+",
                              style:
                                  TextStyle(color: Colors.green, fontSize: 15),
                            ),
                            title: Text(
                              snaps[index]['msg'],
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ),
                          Container(
                            color: const Color.fromARGB(14, 255, 255, 255),
                            width: double.infinity,
                            height: 1,
                            margin: const EdgeInsets.symmetric(
                              horizontal: 50,
                              vertical: 6,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                );
              }
            } else {
              // loading spinner.
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              );
            }
          },
        ),
      ),
      backgroundColor: const Color.fromARGB(255, 12, 12, 12),
    );
  }
}
