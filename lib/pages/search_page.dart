import 'dart:io';
import 'package:challenge_up/plugins/video_player.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:helpers/helpers.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:shared_preferences/shared_preferences.dart';

final pb = PocketBase('https://api.onechallengeup.com');

const urlImg = 'https://api.onechallengeup.com/api/files/';

class SearchPage extends StatefulWidget {
  final dynamic searchid;
  const SearchPage(this.searchid, {Key? key}) : super(key: key);

  @override
  State<SearchPage> createState() => _SearchPageState();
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
  bool namegoto;
  String retoid;
  bool ads;
  bool cache;

  VideoData({
    required this.url,
    required this.key,
    required this.title,
    required this.challenge,
    required this.clickbyme,
    required this.backButton,
    required this.userid,
    required this.videoid,
    required this.namegoto,
    required this.retoid,
    required this.ads,
    required this.cache,
  });
}

class _SearchPageState extends State<SearchPage> {
  final videosArray = [];
  final imgArray = [];
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = true;
  late int totalPages;
  late int initialPage;
  late String retoTitle = 'Ultimos retos';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
    _initializeSearchPageFuture(true, 1);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.offset >=
            _scrollController.position.maxScrollExtent &&
        !_scrollController.position.outOfRange) {
      // Llegamos al final del ScrollView
      if (!_isLoading) {
        _loadMore();
      }
    }
  }

  Future<bool> _initializeSearchPageFuture(bool first, int page) async {
    try {
      if (first) {
        videosArray.clear();
        imgArray.clear();
        setState(() {
          initialPage = page;
        });
      }
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var token = prefs.getString('SHARED_PASSWORD');
      var model = prefs.getString('SHARED_ID');
      pb.authStore.save(token.toString(), model);
      late dynamic searchResult;
      if (widget.searchid == 'none') {
        searchResult = await pb.collection('get_videos_user_profile').getList(
              page: page,
              perPage: 10,
              //filter: 'create_by = "$model"',
              //sort: '-created',
              expand: 'create_by',
            );
      } else {
        var loking = widget.searchid;
        searchResult = await pb.collection('get_videos_user_profile').getList(
              page: page,
              perPage: 10,
              filter: 'reto_id = "$loking"',
              //sort: '-created',
              expand: 'create_by',
            );
      }
      var response = searchResult;
      if (widget.searchid != 'none') {
        retoTitle = response.items[0].toJson()['reto_name'];
      }
      for (var i = 0; i < response.items.length; i++) {
        var snap = response.items[i].toJson();
        // print(snap);
        var name = snap['expand']['create_by']['name'].toString();
        var lastname = snap['expand']['create_by']['lastname'].toString();
        var file =
            '$urlImg${snap['collectionId']}/${snap['id']}/${snap['video']}';
        var videofile = File(file);
        if (i == 4 || i == 9) {
          /// print(i);
          var itemvideo = VideoData(
            url: videofile,
            key: i + 1000,
            title: '${name.toCapitalize()} ${lastname.toCapitalize()}',
            challenge: snap['reto_name'],
            clickbyme: snap['like'],
            backButton: true,
            userid: snap['expand']['create_by']['id'],
            videoid: snap['id'],
            namegoto: false,
            retoid: snap['reto_id'],
            ads: true,
            cache: true,
          );
          videosArray.add(itemvideo);
          /* await */ videoCache(file, videosArray.length);
        }
        var itemvideo = VideoData(
          url: videofile,
          key: i,
          title: '${name.toCapitalize()} ${lastname.toCapitalize()}',
          challenge: snap['reto_name'],
          clickbyme: snap['like'],
          backButton: true,
          userid: snap['expand']['create_by']['id'],
          videoid: snap['id'],
          namegoto: true,
          retoid: snap['reto_id'],
          ads: false,
          cache: false,
        );
        videosArray.add(itemvideo);
        /* await */ videoCache(file, videosArray.length);
        //img
        var img = '$urlImg${snap['collectionId']}/${snap['id']}/${snap['img']}';
        imgArray.add(img);
      }
      setState(() {
        _isLoading = false;
        totalPages = response.totalPages;
        initialPage = page;
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> videoCache(String filedata, int index) async {
    var file = await DefaultCacheManager().getSingleFile(filedata);
    videosArray[index - 1].url = File(file.path);
    videosArray[index - 1].cache = true;
  }

  Future<void> videoPlay(int position) async {
    if (videosArray[position].clickbyme == false) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var token = prefs.getString('SHARED_PASSWORD');
      var model = prefs.getString('SHARED_ID');
      pb.authStore.save(token.toString(), model);
      final resultList = await pb.collection('likes').getList(
            page: 1,
            perPage: 1,
            filter:
                'user_id = "${videosArray[position].userid}" && video_id = "${videosArray[position].videoid}"',
          );
      if (resultList.items.isNotEmpty) {
        var snap = resultList.items[0].toJson();
        videosArray[position] = VideoData(
          url: videosArray[position].url,
          key: videosArray[position].key,
          title: videosArray[position].title,
          challenge: videosArray[position].challenge,
          clickbyme: snap['like'],
          backButton: true,
          userid: videosArray[position].userid,
          videoid: videosArray[position].videoid,
          namegoto: true,
          retoid: videosArray[position].retoid,
          ads: false,
          cache: videosArray[position].cache,
        );
      }
    }
    // ignore: use_build_context_synchronously
    Navigator.push(
      context,
      MaterialPageRoute<void>(
          builder: (BuildContext context) => VideoApp(videosArray, position)),
    );
  }

  Future<bool> _loadMore() async {
    setState(() {
      _isLoading = true;
    });
    if (initialPage + 1 <= totalPages) {
      await _initializeSearchPageFuture(false, initialPage + 1);
    }
    return true;
  }

  Future<void> _refresh() async {
    await _initializeSearchPageFuture(true, 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black12,
        leading: widget.searchid == 'none'
            ? const Icon(
                Icons.video_collection_sharp,
              )
            : InkWell(
                focusColor: Colors.transparent,
                hoverColor: Colors.transparent,
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: () => Navigator.of(context).pop(),
                child: const Icon(
                  Icons.arrow_back_ios_rounded,
                ),
              ),
        title: Text(
          retoTitle,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              children: [
                SizedBox(
                  child: Column(
                    children: [
                      Container(
                        color: const Color.fromARGB(57, 0, 0, 0),
                        width: double.infinity,
                        height: 1,
                        margin: const EdgeInsets.symmetric(
                          vertical: 8,
                        ),
                      ),
                      Builder(
                        builder: (context) {
                          if (imgArray.isEmpty && _isLoading) {
                            return Container(
                              margin: const EdgeInsets.only(top: 80.0),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white),
                                ),
                              ),
                            );
                          } else if (imgArray.isEmpty) {
                            return Container(
                              margin: const EdgeInsets.only(top: 80.0),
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
                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: imgArray.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                childAspectRatio: 1 / 2,
                                crossAxisSpacing: 6,
                                mainAxisSpacing: 6,
                              ),
                              itemBuilder: (context, index) {
                                if (index == imgArray.length) {
                                  return const Center(
                                    child: CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.white),
                                    ),
                                  );
                                } else {
                                  // var snap = snaps[index];
                                  // print(_scrollController.offset);
                                  String thumbnail = imgArray[index];
                                  return InkWell(
                                    onTap: () => videoPlay(index),
                                    child: CachedNetworkImage(
                                      imageUrl: thumbnail,
                                      fit: BoxFit.fitHeight,
                                    ),
                                  );
                                }
                              },
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      backgroundColor: const Color.fromARGB(255, 12, 12, 12),
    );
  }
}
