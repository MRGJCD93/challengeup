import 'dart:io';

import 'package:challenge_up/pages/video_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';

final pb = PocketBase(
    'https://4dee-2800-484-d382-84bc-9595-a4cf-5f6c-7997.ngrok-free.app');
const urlImg =
    'https://4dee-2800-484-d382-84bc-9595-a4cf-5f6c-7997.ngrok-free.app/api/files/';

class ChallengePage extends StatefulWidget {
  const ChallengePage({super.key});

  @override
  State<ChallengePage> createState() => _ChallengePageState();
}

class _ChallengePageState extends State<ChallengePage> {
  Future<dynamic> _initializeChallengePageFuture() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var token = prefs.getString('SHARED_PASSWORD');
      var model = prefs.getString('SHARED_ID');
      pb.authStore.save(token.toString(), model);
      var challengesResult = await pb.collection('retos').getList(
            page: 1,
            perPage: 90,
            filter: 'active = true',
          );
      return challengesResult.toJson();
    } catch (e) {
      var challengesResult = 'An error has occurred';
      return challengesResult;
    }
  }

  Future<dynamic> _selectVideoGallery(id, name) async {
    final List<AssetEntity>? assets = await AssetPicker.pickAssets(
      context,
      pickerConfig: AssetPickerConfig(
        maxAssets: 1,
        requestType: RequestType.video,
        textDelegate: const SpanishAssetPickerTextDelegate(),
        themeColor: Colors.amber,
        specialPickerType: SpecialPickerType.noPreview,
        filterOptions: FilterOptionGroup(
          containsLivePhotos: false,
        ),
      ),
    );
    final asset = assets?.first;
    final file = await asset?.file;
    _pickVideo(file, id, name);
    //final mf = await http.MultipartFile.fromPath('test_file', file.path);
    //final bytes = await entity.originBytes;
    //mf = http.MultipartFile.fromBytes('test_file', bytes);
  }

  void _pickVideo(file, id, name) async {
    // print(file);
    if (file != null) {
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (BuildContext context) => VideoEditor(
            file: File(file.path),
            id: id,
            name: name,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black12,
        leading: const Icon(
          Icons.video_camera_front,
        ),
        title: const Text(
          'Challenges',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: SafeArea(
        child: FutureBuilder(
          future: _initializeChallengePageFuture(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done &&
                snapshot.hasData) {
              if (snapshot.data['items'].length >= 1) {
                var snaps = snapshot.data['items'];
                // print(snaps);
                return Container(
                  margin: const EdgeInsets.only(
                    top: 20.0,
                    left: 10.0,
                    right: 10.0,
                  ),
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 100 / 80,
                      crossAxisSpacing: 25,
                      mainAxisSpacing: 1,
                    ),
                    itemCount: snaps.length,
                    itemBuilder: (BuildContext ctx, index) {
                      var snap = snaps[index];
                      // print(snap);
                      return InkWell(
                        onTap: () => showCupertinoModalBottomSheet(
                          expand: false,
                          context: context,
                          backgroundColor: Colors.transparent,
                          builder: (context) => Material(
                            child: SafeArea(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 10),
                                child: Scaffold(
                                  appBar: AppBar(
                                    backgroundColor: Colors.black,
                                    leading: const Icon(
                                      Icons.numbers,
                                    ),
                                    title: Text(
                                      snap['reto'],
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  body: SingleChildScrollView(
                                    child: Column(
                                      children: [
                                        Container(
                                          margin: const EdgeInsets.only(
                                              top: 15.0, bottom: 15.0),
                                          child: Center(
                                            child: Image.network(
                                              // ignore: prefer_interpolation_to_compose_strings
                                              '${urlImg + snap['collectionId'] + '/' + snap['id']}/' +
                                                  snap['imagen'],
                                              width: 150,
                                              height: 150,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          margin: const EdgeInsets.all(10.0),
                                          child: HtmlWidget(snap['terminos']),
                                        ),
                                        Container(
                                          margin: const EdgeInsets.all(10.0),
                                          child: ElevatedButton(
                                            onPressed: () =>
                                                _selectVideoGallery(
                                                    snap['id'], snap['reto']),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.amber,
                                            ),
                                            child: const Text(
                                              'Unete al reto',
                                              style: TextStyle(
                                                  color: Colors.black),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        focusColor: Colors.transparent,
                        hoverColor: Colors.transparent,
                        splashColor: Colors.transparent,
                        child: Column(
                          children: [
                            Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                  color: Colors.amber,
                                  borderRadius: BorderRadius.circular(15)),
                              child: Image.network(
                                // ignore: prefer_interpolation_to_compose_strings
                                '${urlImg + snap['collectionId'] + '/' + snap['id']}/' +
                                    snap['imagen'],
                                width: 50,
                                height: 50,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.numbers_rounded,
                                  color: Colors.white,
                                ),
                                Expanded(
                                  child: Center(
                                    child: Text(
                                      snap['reto'],
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                      softWrap: false,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              } else {
                return const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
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
