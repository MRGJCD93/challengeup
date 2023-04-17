import 'dart:async';
import 'dart:io';
import 'package:cached_video_player/cached_video_player.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:helpers/helpers.dart';
import 'package:preload_page_view/preload_page_view.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:share_plus/share_plus.dart';

final pb = PocketBase(
    'https://4dee-2800-484-d382-84bc-9595-a4cf-5f6c-7997.ngrok-free.app');

const urlImg =
    'https://4dee-2800-484-d382-84bc-9595-a4cf-5f6c-7997.ngrok-free.app/api/files/';

/// Stateful widget to fetch and then display video content.
class VideoApp extends StatefulWidget {
  final List<dynamic> videoUrl;
  final int position;
  const VideoApp(this.videoUrl, this.position, {Key? key}) : super(key: key);

  @override
  // ignore: library_private_types_in_public_api
  _VideoAppState createState() => _VideoAppState();
}

class VideoData {
  File url;
  int key;
  String title;
  String challenge;
  bool clickbyme;
  bool backButton;
  String userid;
  String videoid;

  VideoData({
    required this.url,
    required this.key,
    required this.title,
    required this.challenge,
    required this.clickbyme,
    required this.backButton,
    required this.userid,
    required this.videoid,
  });
}

class _VideoAppState extends State<VideoApp> {
  List<CachedVideoPlayerController> _controllervideo = [];
  List<Future<void>> _initializeVideoPlayerFuture = [];
  bool _isLoading = true;
  List<bool> clickbyme = [];
  late int initialposition;
  final videosArray = [];
  var pageinit = 3;
  var totalcant = 0;
  final imgArray = [];
  bool checkloadmore = false;

  @override
  void initState() {
    super.initState();
    initialVideoLoad();
  }

  Future<void> initialVideoLoad() async {
    videosArray.addAll(widget.videoUrl);
    _controllervideo = [];
    _initializeVideoPlayerFuture = [];
    initialposition = widget.position;
    totalcant = 0;
    for (var i = 0; i < videosArray.length; i++) {
      totalcant = i;
      clickbyme.add(videosArray[i].clickbyme);
      _controllervideo
          .add(CachedVideoPlayerController.file(videosArray[i].url));
      _initializeVideoPlayerFuture.add(_controllervideo[i].initialize());
      _controllervideo[i].setLooping(true);
    }
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> doalike(userid, videoid, int index) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var token = prefs.getString('SHARED_PASSWORD');
      var model = prefs.getString('SHARED_ID');
      pb.authStore.save(token.toString(), model);
      final body = <String, dynamic>{
        "user_id": userid,
        "video_id": videoid,
        "like": true
      };
      setState(() {
        clickbyme[index] = true;
      });
      await pb.collection('likes').create(body: body);
    } catch (e) {
      // ignore: avoid_print
      print(e);
    }
  }

  Future<void> checklike(int position, String userid, String videoid) async {
    if (clickbyme[position] == false) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var token = prefs.getString('SHARED_PASSWORD');
      var model = prefs.getString('SHARED_ID');
      pb.authStore.save(token.toString(), model);
      final resultList = await pb.collection('likes').getList(
            page: 1,
            perPage: 1,
            filter: 'user_id = "$userid" && video_id = "$videoid"',
          );
      if (resultList.items.isNotEmpty) {
        var snap = resultList.items[0].toJson();
        clickbyme[position] = snap['like'];
        setState(() {});
      }
    }
  }

  Future<bool> loadmorevideoprofile(int page) async {
    try {
      setState(() {
        checkloadmore = true;
      });
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var token = prefs.getString('SHARED_PASSWORD');
      var model = prefs.getString('SHARED_ID');
      pb.authStore.save(token.toString(), model);
      var profileResult =
          await pb.collection('get_videos_user_profile').getList(
                page: page,
                perPage: 5,
                filter: 'create_by = "$model"',
                //sort: '-created',
                expand: 'create_by',
              );
      var response = profileResult;
      for (var i = 0; i < response.items.length; i++) {
        var newkey = ((page * 5) - 5) + i;
        var snap = response.items[i].toJson();
        var name = snap['expand']['create_by']['name'].toString();
        var lastname = snap['expand']['create_by']['lastname'].toString();
        var file = await DefaultCacheManager().getSingleFile(
            // ignore: prefer_interpolation_to_compose_strings
            '${urlImg + snap['collectionId'] + '/' + snap['id']}/' +
                snap['video']);
        var videofile = File(file.path);
        var itemvideo = VideoData(
          // ignore: prefer_interpolation_to_compose_strings
          url: videofile,
          key: newkey,
          title: '${name.toCapitalize()} ${lastname.toCapitalize()}',
          challenge: snap['reto_name'],
          clickbyme: snap['like'],
          backButton: true,
          userid: snap['expand']['create_by']['id'],
          videoid: snap['id'],
        );
        //
        videosArray.add(itemvideo);
        //
        clickbyme.add(snap['like']);
        _controllervideo.add(CachedVideoPlayerController.file(videofile));
        _initializeVideoPlayerFuture.add(_controllervideo[newkey].initialize());
        _controllervideo[newkey].setLooping(true);
        //img
        // ignore: prefer_interpolation_to_compose_strings
        var img = '${urlImg + snap['collectionId'] + '/' + snap['id']}/' +
            snap['img'];
        imgArray.add(img);
      }
      pageinit = page + 1;
      setState(() {
        checkloadmore = false;
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> sharefunction() async {
    // deep link de app
    const link = 'myapp://example.com/mypage';
    try {
      await Share.share(link);
    } catch (e) {
      // ignore: avoid_print
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) {
        if (_controllervideo.isNotEmpty && !_isLoading) {
          return PreloadPageView.builder(
            scrollDirection: Axis.vertical,
            itemCount: videosArray.length,
            preloadPagesCount: videosArray.length,
            controller: PreloadPageController(initialPage: initialposition),
            onPageChanged: (value) {
              checklike(
                value,
                videosArray[value].userid,
                videosArray[value].videoid,
              );
              if (value + 5 >= videosArray.length) {
                if (checkloadmore == false) {
                  loadmorevideoprofile(pageinit);
                }
              }
            },
            itemBuilder: (context, index) {
              if (videosArray[index].backButton) {
                return Scaffold(
                  extendBodyBehindAppBar: true,
                  appBar: AppBar(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    leading: InkWell(
                      focusColor: Colors.transparent,
                      hoverColor: Colors.transparent,
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      onTap: () => Navigator.of(context).pop(),
                      child: const Icon(
                        Icons.arrow_back_ios_rounded,
                      ),
                    ),
                  ),
                  body: FutureBuilder(
                    future: _initializeVideoPlayerFuture[index],
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.done) {
                        // If the VideoPlayerController has finished initialization, use
                        // the data it provides to limit the aspect ratio of the video.
                        return VisibilityDetector(
                          key: Key(videosArray[index].url.toString()),
                          onVisibilityChanged: (visibilityInfo) {
                            var visiblePercentage =
                                visibilityInfo.visibleFraction * 100;
                            if (visiblePercentage >= 99) {
                              _controllervideo[index].play();
                            } else {
                              _controllervideo[index].pause();
                            }
                          },
                          child: Center(
                            // Use the VideoPlayer widget to display the video.
                            child: TextButton(
                              style: TextButton.styleFrom(
                                backgroundColor: Colors.black,
                                padding: const EdgeInsets.all(0.0),
                              ),
                              onPressed: () {
                                _controllervideo[index].value.isPlaying
                                    ? _controllervideo[index].pause()
                                    : _controllervideo[index].play();
                              },
                              child: CachedVideoPlayer(_controllervideo[index]),
                            ),
                          ),
                        );
                      } else {
                        // If the VideoPlayerController is still initializing, show a
                        // loading spinner.
                        return const Center(
                          child: CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        );
                      }
                    },
                  ),
                  backgroundColor: const Color.fromARGB(255, 12, 12, 12),
                  floatingActionButtonLocation:
                      FloatingActionButtonLocation.endDocked,
                  floatingActionButton: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(bottom: 15.0),
                        child: FloatingActionButton(
                          onPressed: () {
                            if (clickbyme[index] == false) {
                              doalike(
                                videosArray[index].userid,
                                videosArray[index].videoid,
                                index,
                              );
                            }
                          },
                          heroTag: null,
                          backgroundColor: clickbyme[index]
                              ? const Color.fromARGB(228, 67, 80, 196)
                              : const Color.fromARGB(255, 163, 162, 162),
                          autofocus: false,
                          child: const Icon(
                            color: Colors.white,
                            Icons.thumb_up,
                          ),
                        ),
                      ),
                      FloatingActionButton(
                        onPressed: () {
                          // codigo de compartir
                          sharefunction();
                        },
                        heroTag: null,
                        backgroundColor: Colors.transparent,
                        autofocus: false,
                        child: const Icon(
                          color: Colors.white,
                          Icons.share,
                        ),
                      ),
                    ],
                  ),
                  bottomSheet: Container(
                    height: 95.0,
                    color: Colors.black,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20.0, vertical: 20.0),
                    child: ListView(
                      physics: const NeverScrollableScrollPhysics(),
                      children: <Widget>[
                        Text(
                          videosArray[index].title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            shadows: <Shadow>[
                              Shadow(
                                offset: Offset(0.8, 1.5),
                                blurRadius: 3.0,
                                color: Color.fromARGB(56, 255, 255, 255),
                              ),
                              Shadow(
                                offset: Offset(1.0, 1.8),
                                blurRadius: 8.0,
                                color: Color.fromARGB(48, 255, 255, 255),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 0.5, vertical: 9.0),
                          child: Text(
                            videosArray[index].challenge,
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              } else {
                return Scaffold(
                  /* extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: InkWell(
            onTap: () => Navigator.of(context).pop(),
            child: const Icon(
              Icons.arrow_back_ios_rounded,
            ),
          ),
        ), */
                  body: FutureBuilder(
                    future: _initializeVideoPlayerFuture[index],
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.done) {
                        // If the VideoPlayerController has finished initialization, use
                        // the data it provides to limit the aspect ratio of the video.
                        return VisibilityDetector(
                          key: Key(videosArray[index].url.toString()),
                          onVisibilityChanged: (visibilityInfo) {
                            var visiblePercentage =
                                visibilityInfo.visibleFraction * 100;
                            if (visiblePercentage >= 99) {
                              _controllervideo[index].play();
                            } else {
                              _controllervideo[index].pause();
                            }
                          },
                          child: Center(
                            // Use the VideoPlayer widget to display the video.
                            child: TextButton(
                              style: TextButton.styleFrom(
                                backgroundColor: Colors.black,
                                padding: const EdgeInsets.all(0.0),
                              ),
                              onPressed: () {
                                _controllervideo[index].value.isPlaying
                                    ? _controllervideo[index].pause()
                                    : _controllervideo[index].play();
                              },
                              child: CachedVideoPlayer(_controllervideo[index]),
                            ),
                          ),
                        );
                      } else {
                        // If the VideoPlayerController is still initializing, show a
                        // loading spinner.
                        return const Center(
                          child: CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        );
                      }
                    },
                  ),
                  backgroundColor: const Color.fromARGB(255, 12, 12, 12),
                  floatingActionButton: FloatingActionButton(
                    onPressed: () {
                      setState(() {
                        if (clickbyme[index] == false) {
                          clickbyme[index] = true;
                          // fetch code
                        }
                      });
                    },
                    heroTag: null,
                    backgroundColor: clickbyme[index]
                        ? const Color.fromARGB(228, 67, 80, 196)
                        : const Color.fromARGB(255, 163, 162, 162),
                    autofocus: false,
                    child: const Icon(
                      color: Colors.white,
                      Icons.thumb_up,
                    ),
                  ),
                  bottomSheet: Container(
                    height: 95.0,
                    color: Colors.black,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20.0, vertical: 20.0),
                    child: ListView(
                      physics: const NeverScrollableScrollPhysics(),
                      children: <Widget>[
                        Text(
                          videosArray[index].title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            shadows: <Shadow>[
                              Shadow(
                                offset: Offset(0.8, 1.5),
                                blurRadius: 3.0,
                                color: Color.fromARGB(56, 255, 255, 255),
                              ),
                              Shadow(
                                offset: Offset(1.0, 1.8),
                                blurRadius: 8.0,
                                color: Color.fromARGB(48, 255, 255, 255),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 0.5, vertical: 9.0),
                          child: Text(
                            videosArray[index].challenge,
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
            },
          );
        } else {
          // loading spinner.
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          );
        }
      },
    );
  }
}
