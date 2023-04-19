import 'dart:io';
import 'package:another_flutter_splash_screen/another_flutter_splash_screen.dart';
import 'package:challenge_up/plugins/crop.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:helpers/helpers.dart' show OpacityTransition;
import 'package:video_compress/video_compress.dart';
import 'package:video_editor/video_editor.dart';
import 'package:status_alert/status_alert.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

final pb = PocketBase(
    'https://4dee-2800-484-d382-84bc-9595-a4cf-5f6c-7997.ngrok-free.app');

//-------------------//
//VIDEO EDITOR SCREEN//
//-------------------//
class VideoEditor extends StatefulWidget {
  const VideoEditor(
      {super.key, required this.file, required this.id, required this.name});

  final File file;
  final dynamic id;
  final dynamic name;

  @override
  State<VideoEditor> createState() => _VideoEditorState();
}

class _VideoEditorState extends State<VideoEditor> {
  final _exportingProgress = ValueNotifier<double>(0.0);
  final _isExporting = ValueNotifier<bool>(false);
  final double height = 60;

  late final VideoEditorController _controller = VideoEditorController.file(
    widget.file,
    minDuration: const Duration(seconds: 1),
    maxDuration: const Duration(seconds: 60),
  );

  @override
  void initState() {
    super.initState();
    _controller
        .initialize(aspectRatio: 9 / 16)
        .then((_) => setState(() {}))
        .catchError((error) {
      // handle minumum duration bigger than video duration error
      Navigator.pop(context);
    }, test: (e) => e is VideoMinDurationError);
  }

  @override
  void dispose() {
    _exportingProgress.dispose();
    _isExporting.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _showErrorSnackBar(String message) =>
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 1),
        ),
      );

  void _exportVideo() async {
    _exportingProgress.value = 0;
    _isExporting.value = true;
    // NOTE: To use `-crf 1` and [VideoExportPreset] you need `ffmpeg_kit_flutter_min_gpl` package (with `ffmpeg_kit` only it won't work)
    await _controller.exportVideo(
      // format: VideoExportFormat.gif,
      // preset: VideoExportPreset.medium,
      // customInstruction: "-crf 17",
      onProgress: (stats, value) => _exportingProgress.value = value,
      onError: (e, s) => _showErrorSnackBar("Error on export video :("),
      onCompleted: (file) async {
        _isExporting.value = false;
        if (!mounted) return;

        /* showDialog(
          context: context,
          builder: (_) => VideoResultPopup(video: file),
        ); */
        // Ask the user to save it
        try {
          _controller.video.pause();
          final params = SaveFileDialogParams(sourceFilePath: file.path);
          final finalPath = await FlutterFileDialog.saveFile(params: params);

          if (finalPath != null) {
            // ignore: use_build_context_synchronously
            StatusAlert.show(
              context,
              duration: const Duration(seconds: 2),
              title: 'Guardado',
              subtitle: '',
              configuration: const IconConfiguration(icon: Icons.done),
              maxWidth: 260,
            );
          }
        } catch (e) {
          StatusAlert.show(
            context,
            duration: const Duration(seconds: 2),
            title: 'Error',
            subtitle: 'An error occurred while saving the video',
            configuration: const IconConfiguration(icon: Icons.done),
            maxWidth: 260,
          );
        }
      },
    );
  }

  void _exportCover() async {
    await _controller.extractCover(
      onError: (e, s) => _showErrorSnackBar("Error on cover exportation :("),
      onCompleted: (cover) async {
        if (!mounted) return;

        /* showDialog(
          context: context,
          builder: (_) => CoverResultPopup(cover: cover),
        ); */
        // Ask the user to save it
        try {
          final params = SaveFileDialogParams(sourceFilePath: cover.path);
          final finalPath = await FlutterFileDialog.saveFile(params: params);

          if (finalPath != null) {
            // ignore: use_build_context_synchronously
            StatusAlert.show(
              context,
              duration: const Duration(seconds: 2),
              title: 'Guardado',
              subtitle: '',
              configuration: const IconConfiguration(icon: Icons.done),
              maxWidth: 260,
            );
          }
        } catch (e) {
          StatusAlert.show(
            context,
            duration: const Duration(seconds: 2),
            title: 'Error',
            subtitle: 'An error occurred while saving the image',
            configuration: const IconConfiguration(icon: Icons.done),
            maxWidth: 260,
          );
        }
      },
    );
  }

  void _uploadVideo() async {
    await _controller.extractCover(
      onError: (e, s) => _showErrorSnackBar("Error on cover exportation :("),
      onCompleted: (cover) async {
        if (!mounted) return;
        _exportingProgress.value = 0;
        _isExporting.value = true;
        await _controller.exportVideo(
          onProgress: (stats, value) => _exportingProgress.value = value,
          onError: (e, s) => _showErrorSnackBar("Error on export video :("),
          onCompleted: (file) async {
            _isExporting.value = false;
            if (!mounted) return;

            try {
              _controller.video.pause();
              // print(cover.path);
              // print(file.path);
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (BuildContext context) => LoadingSplashPage(
                    file: file.path,
                    cover: cover.path,
                    id: widget.id,
                    name: widget.name,
                  ),
                ),
              );
            } catch (e) {
              // ignore: avoid_print
              print(e);
              StatusAlert.show(
                context,
                duration: const Duration(seconds: 2),
                title: 'Error',
                subtitle: 'An error on export video',
                configuration: const IconConfiguration(icon: Icons.done),
                maxWidth: 260,
              );
            }
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: _controller.initialized
            ? SafeArea(
                child: Stack(
                  children: [
                    Column(
                      children: [
                        _topNavBar(),
                        Expanded(
                          child: DefaultTabController(
                            length: 2,
                            child: Column(
                              children: [
                                Expanded(
                                  child: TabBarView(
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    children: [
                                      Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          CropGridViewer.preview(
                                              controller: _controller),
                                          AnimatedBuilder(
                                            animation: _controller.video,
                                            builder: (_, __) =>
                                                OpacityTransition(
                                              visible: !_controller.isPlaying,
                                              child: GestureDetector(
                                                onTap: _controller.video.play,
                                                child: Container(
                                                  width: 40,
                                                  height: 40,
                                                  decoration:
                                                      const BoxDecoration(
                                                    color: Colors.white,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: const Icon(
                                                    Icons.play_arrow,
                                                    color: Colors.black,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      CoverViewer(controller: _controller)
                                    ],
                                  ),
                                ),
                                Container(
                                  height: 200,
                                  margin: const EdgeInsets.only(top: 10),
                                  child: Column(
                                    children: [
                                      TabBar(
                                        tabs: [
                                          Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: const [
                                                Padding(
                                                    padding: EdgeInsets.all(5),
                                                    child: Icon(
                                                      Icons.content_cut,
                                                    )),
                                                Text('Recortar')
                                              ]),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: const [
                                              Padding(
                                                  padding: EdgeInsets.all(5),
                                                  child:
                                                      Icon(Icons.video_label)),
                                              Text('Cover')
                                            ],
                                          ),
                                        ],
                                      ),
                                      Expanded(
                                        child: TabBarView(
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          children: [
                                            Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: _trimSlider(),
                                            ),
                                            _coverSelection(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                ValueListenableBuilder(
                                  valueListenable: _isExporting,
                                  builder: (_, bool export, __) =>
                                      OpacityTransition(
                                    visible: export,
                                    child: AlertDialog(
                                      title: ValueListenableBuilder(
                                        valueListenable: _exportingProgress,
                                        builder: (_, double value, __) => Text(
                                          "Exporting video ${(value * 100).ceil()}%",
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        )
                      ],
                    )
                  ],
                ),
              )
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Widget _topNavBar() {
    return SafeArea(
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            Expanded(
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(
                  Icons.exit_to_app,
                  color: Colors.white,
                ),
                tooltip: 'Leave editor',
              ),
            ),
            const VerticalDivider(endIndent: 22, indent: 22),
            Expanded(
              child: IconButton(
                onPressed: () =>
                    _controller.rotate90Degrees(RotateDirection.left),
                icon: const Icon(
                  Icons.rotate_left,
                  color: Colors.white,
                ),
                tooltip: 'Rotate unclockwise',
              ),
            ),
            Expanded(
              child: IconButton(
                onPressed: () =>
                    _controller.rotate90Degrees(RotateDirection.right),
                icon: const Icon(
                  Icons.rotate_right,
                  color: Colors.white,
                ),
                tooltip: 'Rotate clockwise',
              ),
            ),
            Expanded(
              child: IconButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) => CropScreen(controller: _controller),
                  ),
                ),
                icon: const Icon(
                  Icons.crop,
                  color: Colors.white,
                ),
                tooltip: 'Open crop screen',
              ),
            ),
            const VerticalDivider(endIndent: 22, indent: 22),
            Expanded(
              child: PopupMenuButton(
                tooltip: 'Abrir menu',
                icon: const Icon(
                  Icons.save,
                  color: Colors.white,
                ),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    onTap: _exportCover,
                    child: const Text('Guardar cover'),
                  ),
                  PopupMenuItem(
                    onTap: _exportVideo,
                    child: const Text('Guardar video'),
                  ),
                  PopupMenuItem(
                    onTap: _uploadVideo,
                    child: const Text('Subir video'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String formatter(Duration duration) => [
        duration.inMinutes.remainder(60).toString().padLeft(2, '0'),
        duration.inSeconds.remainder(60).toString().padLeft(2, '0')
      ].join(":");

  List<Widget> _trimSlider() {
    return [
      AnimatedBuilder(
        animation: Listenable.merge([
          _controller,
          _controller.video,
        ]),
        builder: (_, __) {
          final duration = _controller.videoDuration.inSeconds;
          final pos = _controller.trimPosition * duration;

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: height / 4),
            child: Row(children: [
              Text(formatter(Duration(seconds: pos.toInt()))),
              const Expanded(child: SizedBox()),
              OpacityTransition(
                visible: _controller.isTrimming,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(formatter(_controller.startTrim)),
                  const SizedBox(width: 10),
                  Text(formatter(_controller.endTrim)),
                ]),
              ),
            ]),
          );
        },
      ),
      Container(
        width: MediaQuery.of(context).size.width,
        margin: EdgeInsets.symmetric(vertical: height / 4),
        child: TrimSlider(
          controller: _controller,
          height: height,
          horizontalMargin: height / 4,
          child: TrimTimeline(
            controller: _controller,
            padding: const EdgeInsets.only(top: 10),
          ),
        ),
      )
    ];
  }

  Widget _coverSelection() {
    return SingleChildScrollView(
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(15),
          child: CoverSelection(
            controller: _controller,
            size: height + 10,
            quantity: 8,
            selectedCoverBuilder: (cover, size) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  cover,
                  Icon(
                    Icons.check_circle,
                    color: const CoverSelectionStyle().selectedBorderColor,
                  )
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class LoadingSplashPage extends StatefulWidget {
  const LoadingSplashPage(
      {super.key,
      required String this.file,
      required String this.cover,
      required this.id,
      required this.name});

  final dynamic file;
  final dynamic cover;
  final dynamic id;
  final dynamic name;

  @override
  State<LoadingSplashPage> createState() => _LoadingSplashPageState();
}

class _LoadingSplashPageState extends State<LoadingSplashPage> {
  bool statusLogin = true;
  bool statustimef = false;

  Future<void> checklogin() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    statusLogin = prefs.getBool('SHARED_LOGGED') ?? false;
    statustimef = prefs.getBool('SHARED_FIRST_TIME') ?? false;
  }

  Future<void> loadVideo() async {
    try {
      MediaInfo? mediaInfo = await VideoCompress.compressVideo(
        widget.file,
        quality: VideoQuality.DefaultQuality,
        deleteOrigin: true, // It's false by default
      );
      //print(mediaInfo?.path);
      var pathfile = mediaInfo?.path;
      var bytescover =
          (await rootBundle.load(widget.cover)).buffer.asUint8List();
      var bytesfile =
          (await rootBundle.load(pathfile.toString())).buffer.asUint8List();
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var token = prefs.getString('SHARED_PASSWORD');
      var model = prefs.getString('SHARED_ID');
      pb.authStore.save(token.toString(), model);
      //
      final body = <String, dynamic>{
        "create_by": model,
        "reto_id": widget.id,
        "reto_name": widget.name
      };
      // save in db
      await pb.collection('videos').create(
        body: body,
        files: [
          http.MultipartFile.fromBytes(
            'img',
            bytescover,
            filename: 'cover.jpg',
          ),
          http.MultipartFile.fromBytes(
            'video',
            bytesfile,
            filename: 'video.mp4',
          ),
        ],
      );
    } catch (e) {
      // ignore: avoid_print
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FlutterSplashScreen.gif(
      gifPath: 'assets/gifs/loading.gif',
      gifWidth: 269,
      gifHeight: 474,
      defaultNextScreen: null,
      duration: const Duration(milliseconds: 60515),
      onInit: () async {
        await loadVideo().then(
          (value) => Navigator.pushNamed(context, '/'),
        );
      },
      onEnd: () async {},
    );
  }
}
