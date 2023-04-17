import 'package:challenge_up/plugins/video_player.dart';
import 'package:flutter/material.dart';
import 'package:preload_page_view/preload_page_view.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class VideoData {
  String url;
  int key;
  String title;
  String challenge;
  bool clickbyme;
  bool backButton;

  VideoData({
    required this.url,
    required this.key,
    required this.title,
    required this.challenge,
    required this.clickbyme,
    required this.backButton,
  });
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    final List<VideoData> videos = [
      VideoData(
        url:
            "https://vod-progressive.akamaized.net/exp=1678740421~acl=%2Fvimeo-prod-skyfire-std-us%2F01%2F1002%2F17%2F430014215%2F1867931037.mp4~hmac=43c5878bb883cb40f793ad162570d2e0000304746a61f0f8205ea05c1adaf6d2/vimeo-prod-skyfire-std-us/01/1002/17/430014215/1867931037.mp4",
        key: 0,
        title: 'video 1 prueba exitosa',
        challenge: '#VideoChallengeUp1',
        clickbyme: false,
        backButton: false,
      ),
      VideoData(
        url:
            "https://vod-progressive.akamaized.net/exp=1674508834~acl=%2Fvimeo-prod-skyfire-std-us%2F01%2F4606%2F15%2F398033943%2F1695458758.mp4~hmac=11ba6f95f0190d4f097dea9d394b4f53d75aa978047a32f52286dc678fc0b711/vimeo-prod-skyfire-std-us/01/4606/15/398033943/1695458758.mp4",
        key: 1,
        title: 'video 2 prueba exitosa',
        challenge: '#VideoChallengeUp2',
        clickbyme: true,
        backButton: false,
      ),
      VideoData(
        url:
            "https://vod-progressive.akamaized.net/exp=1674508857~acl=%2Fvimeo-prod-skyfire-std-us%2F01%2F4299%2F20%2F521498586%2F2436429813.mp4~hmac=4c049b251091c9dfcbb1d8167af1c74334847d6dd0c2d9445a2d336334821722/vimeo-prod-skyfire-std-us/01/4299/20/521498586/2436429813.mp4",
        key: 2,
        title: 'video 3 prueba exitosa',
        challenge: '#VideoChallengeUp3',
        clickbyme: false,
        backButton: false,
      ),
      VideoData(
        url:
            "https://vod-progressive.akamaized.net/exp=1674508883~acl=%2Fvimeo-prod-skyfire-std-us%2F01%2F4776%2F18%2F473881588%2F2112909500.mp4~hmac=37c78a0e8b4d31023a26722c5ac5889109a2fa8632872e875241ec781b6655c7/vimeo-prod-skyfire-std-us/01/4776/18/473881588/2112909500.mp4",
        key: 3,
        title: 'video 4 prueba exitosa',
        challenge: '#VideoChallengeUp4',
        clickbyme: true,
        backButton: false,
      ),
      VideoData(
        url:
            "https://vod-progressive.akamaized.net/exp=1674508906~acl=%2Fvimeo-prod-skyfire-std-us%2F01%2F4326%2F20%2F521634267%2F2436716909.mp4~hmac=98d213db21ccded5591b5d0fa02c678fbdb1e2bbe5538b9e1edb96c962b8ba7e/vimeo-prod-skyfire-std-us/01/4326/20/521634267/2436716909.mp4",
        key: 3,
        title: 'video 5 prueba exitosa',
        challenge: '#VideoChallengeUp5',
        clickbyme: false,
        backButton: false,
      ),
    ];

    return PreloadPageView.builder(
      scrollDirection: Axis.vertical,
      itemCount: videos.length,
      itemBuilder: (context, index) {
        try {
          return Container(); //VideoApp(videos[index]);
        } catch (e) {
          //print(e);
          return Container();
        }
      },
      preloadPagesCount: 5,
      onPageChanged: (int position) {
        // print('page changed. current: $position');
      },
    );
  }
}
