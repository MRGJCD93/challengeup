import 'dart:io';
import 'package:challenge_up/pages/info_page.dart';
import 'package:challenge_up/pages/login_page.dart';
import 'package:challenge_up/pages/reward_page.dart';
import 'package:challenge_up/plugins/video_player.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:helpers/helpers.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';
import 'package:http/http.dart' as http;

final pb = PocketBase('https://api.onechallengeup.com');

const urlImg = 'https://api.onechallengeup.com/api/files/';

class ProfilePage extends StatefulWidget {
  final dynamic profileid;
  const ProfilePage(this.profileid, {Key? key}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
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

class _ProfilePageState extends State<ProfilePage> {
  final videosArray = [];
  final imgArray = [];
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = true;
  late int totalPages;
  late int initialPage;
  late String profilepicid = '';
  late String profilename = '';
  late String profilefollowers = '0';
  late String profilepic =
      '${urlImg}odk0xavdu4wfz8f/hoc1dlh8ry1n7xu/628298_anonym_avatar_default_head_person_icon_XLzphcoSaO.png';
  late bool isfollowing = false;
  late bool followready = false;
  late String followid = '';
  late bool loadfollow = false;
  late String terminosHtml = '';
  late String privacidadHtml = '';
  late String nosotrosHtml = '';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
    _initializeProfilePageFuture();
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

  Future<void> _initializeProfilePageFuture() async {
    await getFollow();
    await loadprofilepic();
    await loadProfileFollow();
    await loadfirstvideos(true, 1);
    if (widget.profileid == 'none') {
      await getCompanyDocs();
    }
  }

  Future<void> getCompanyDocs() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var token = prefs.getString('SHARED_PASSWORD');
    var model = prefs.getString('SHARED_ID');
    pb.authStore.save(token.toString(), model);
    final response = await pb.collection('company').getList(
          page: 1,
          perPage: 10,
        );
    // print(response.toJson());
    var terminos = '';
    var privacidad = '';
    var nosotros = '';
    for (var i = 0; i < response.items.length; i++) {
      var snap = response.items[i].toJson();
      if (snap['id_text'] == 'terminos') {
        terminos = snap['text'];
      }
      if (snap['id_text'] == 'privacidad') {
        privacidad = snap['text'];
      }
      if (snap['id_text'] == 'nosotros') {
        nosotros = snap['text'];
      }
    }
    setState(() {
      terminosHtml = terminos;
      privacidadHtml = privacidad;
      nosotrosHtml = nosotros;
    });
  }

  Future<void> loadProfileFollow() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var token = prefs.getString('SHARED_PASSWORD');
      String? model = widget.profileid.toString();
      if (widget.profileid == 'none') {
        model = prefs.getString('SHARED_ID');
      }
      pb.authStore.save(token.toString(), model);
      final resultList = await pb.collection('get_follows_number').getList(
            page: 1,
            perPage: 1,
            filter: 'follow >= "$model"',
          );
      // print(resultList.toJson());
      if (resultList.items.isNotEmpty) {
        var snap = resultList.items[0].toJson();
        profilefollowers = snap['total'].toString();
      }
    } catch (e) {
      // ignore: avoid_print
      print(e);
    }
  }

  Future<void> loadprofilepic() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var token = prefs.getString('SHARED_PASSWORD');
    String? model = widget.profileid.toString();
    if (widget.profileid == 'none') {
      model = prefs.getString('SHARED_ID');
    }
    pb.authStore.save(token.toString(), model);
    var profileResult = await pb.collection('profile_pic').getList(
          page: 1,
          perPage: 1,
          filter: 'user_id = "$model"',
          expand: 'user_id',
        );
    var res = profileResult;
    // print(res.toJson());
    if (res.items.isNotEmpty) {
      var snap = res.items[0].toJson();
      profilepic =
          '$urlImg${snap['collectionId']}/${snap['id']}/${snap['img']}';
      profilepicid = snap['id'];
      var name = snap['expand']['user_id']['name'].toString();
      var lastname = snap['expand']['user_id']['lastname'].toString();
      profilename = '${name.toCapitalize()} ${lastname.toCapitalize()}';
    }
  }

  Future<void> _selectImgGalleryclick(action) async {
    if (action == 'none') {
      await _selectImgGallery();
    }
  }

  Future<dynamic> _selectImgGallery() async {
    final List<AssetEntity>? assets = await AssetPicker.pickAssets(
      context,
      pickerConfig: AssetPickerConfig(
        maxAssets: 1,
        requestType: RequestType.image,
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
    var imgpath = file?.path;
    if (imgpath != null) {
      var bytesImg =
          (await rootBundle.load(imgpath.toString())).buffer.asUint8List();
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var token = prefs.getString('SHARED_PASSWORD');
      var model = prefs.getString('SHARED_ID');
      pb.authStore.save(token.toString(), model);
      //
      if (profilepic ==
          '${urlImg}odk0xavdu4wfz8f/hoc1dlh8ry1n7xu/628298_anonym_avatar_default_head_person_icon_XLzphcoSaO.png') {
        final body = <String, dynamic>{
          "user_id": model,
        };
        // save in db
        await pb.collection('profile_pic').create(
          body: body,
          files: [
            http.MultipartFile.fromBytes(
              'img',
              bytesImg,
              filename: 'img.jpg',
            ),
          ],
        );
      } else {
        final body = <String, dynamic>{
          "user_id": "$model",
        };
        await pb.collection('profile_pic').update(
          profilepicid,
          body: body,
          files: [
            http.MultipartFile.fromBytes(
              'img',
              bytesImg,
              filename: 'img.jpg',
            ),
          ],
        );
      }
      await _initializeProfilePageFuture();
    }
  }

  Future<bool> loadfirstvideos(bool first, int page) async {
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
      String? model = widget.profileid.toString();
      if (widget.profileid == 'none') {
        model = prefs.getString('SHARED_ID');
      }
      pb.authStore.save(token.toString(), model);
      var profileResult =
          await pb.collection('get_videos_user_profile').getList(
                page: page,
                perPage: 10,
                filter: 'create_by = "$model"',
                //sort: '-created',
                expand: 'create_by',
              );
      var response = profileResult;
      for (var i = 0; i < response.items.length; i++) {
        var snap = response.items[i].toJson();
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
          namegoto: false,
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
          namegoto: false,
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
      await loadfirstvideos(false, initialPage + 1);
    }
    return true;
  }

  Future<void> _refresh() async {
    await _initializeProfilePageFuture();
  }

  Future<void> signout() async {
    pb.authStore.clear();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool("SHARED_LOGGED", false);
    await prefs.setString("SHARED_USER", '');
    await prefs.setString("SHARED_PASSWORD", '');
    await prefs.setString("SHARED_ID", '');
    // await prefs.setBool("SHARED_FIRST_TIME", false);
    // ignore: use_build_context_synchronously
    Navigator.push(
        context, MaterialPageRoute(builder: (context) => const LoginPage()));
  }

  Future<void> getFollow() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var token = prefs.getString('SHARED_PASSWORD');
    var idtofollow = widget.profileid.toString();
    var idfollower = prefs.getString('SHARED_ID');
    pb.authStore.save(token.toString(), idfollower);
    final resultList = await pb.collection('follows').getList(
          page: 1,
          perPage: 1,
          filter: 'user = "$idfollower" && follow = "$idtofollow"',
        );
    if (resultList.items.isNotEmpty) {
      var followstatusid = resultList.items[0].toJson()['id'];
      var followstatus = resultList.items[0].toJson()['status'];
      if (followstatus) {
        setState(() {
          followid = followstatusid;
          isfollowing = true;
          followready = true;
        });
      } else {
        setState(() {
          followid = followstatusid;
          isfollowing = false;
          followready = true;
        });
      }
    } else {
      setState(() {
        isfollowing = false;
        followready = false;
      });
    }
  }

  Future<void> followuser() async {
    setState(() {
      loadfollow = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var token = prefs.getString('SHARED_PASSWORD');
    var idtofollow = widget.profileid.toString();
    var idfollower = prefs.getString('SHARED_ID');
    pb.authStore.save(token.toString(), idfollower);
    final body = <String, dynamic>{
      "user": idfollower,
      "follow": idtofollow,
      "status": true
    };
    if (followready) {
      await pb.collection('follows').update(followid, body: body);
    } else {
      await pb.collection('follows').create(body: body);
    }
    await getFollow();
    var newnumberfollowers = int.parse(profilefollowers) + 1;
    setState(() {
      profilefollowers = newnumberfollowers.toString();
      isfollowing = true;
      loadfollow = false;
    });
  }

  Future<void> unfollowuser() async {
    setState(() {
      loadfollow = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var token = prefs.getString('SHARED_PASSWORD');
    var idtofollow = widget.profileid.toString();
    var idfollower = prefs.getString('SHARED_ID');
    pb.authStore.save(token.toString(), idfollower);
    final body = <String, dynamic>{
      "user": idfollower,
      "follow": idtofollow,
      "status": false
    };
    await pb.collection('follows').update(followid, body: body);
    var newnumberfollowers = int.parse(profilefollowers) - 1;
    setState(() {
      profilefollowers = newnumberfollowers.toString();
      isfollowing = false;
      loadfollow = false;
    });
  }

  Future<void> moreInfo(dynamic data) async {
    // ignore: use_build_context_synchronously
    Navigator.push(
      context,
      MaterialPageRoute<void>(
          builder: (BuildContext context) => InfoPage(data)),
    );
  }

  Future<void> gotoreward() async {
    // ignore: use_build_context_synchronously
    Navigator.push(
      context,
      MaterialPageRoute<void>(
          builder: (BuildContext context) => const RewardPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black12,
        leading: widget.profileid == 'none'
            ? const Icon(
                Icons.person,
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
        actions: <Widget>[
          InkWell(
              onTap: () => showCupertinoModalBottomSheet(
                    expand: false,
                    context: context,
                    backgroundColor: Colors.transparent,
                    builder: (context) => Material(
                      child: SafeArea(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 10),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              ListTile(
                                title: const Text('Sobre nosotros'),
                                leading: const Icon(Icons.info_outline),
                                onTap: () => moreInfo(nosotrosHtml),
                              ),
                              ListTile(
                                title: const Text('Recompenzas'),
                                leading: const Icon(Icons.attach_money),
                                onTap: () => gotoreward(),
                              ),
                              ListTile(
                                title: const Text('Privacidad'),
                                leading: const Icon(Icons.privacy_tip_outlined),
                                onTap: () => moreInfo(privacidadHtml),
                              ),
                              ListTile(
                                title: const Text('Terminos'),
                                leading:
                                    const Icon(Icons.file_present_outlined),
                                onTap: () => moreInfo(terminosHtml),
                              ),
                              ListTile(
                                title: const Text('Salir'),
                                leading: const Icon(Icons.exit_to_app),
                                onTap: () async => {signout()},
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              child: widget.profileid == 'none'
                  ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 15.0),
                      child: const Icon(Icons.more_horiz),
                    )
                  : Container()),
        ],
        title: Text(
          profilename,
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            height: 115,
                          ),
                          InkWell(
                            focusColor: Colors.transparent,
                            hoverColor: Colors.transparent,
                            splashColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            onTap: () =>
                                _selectImgGalleryclick(widget.profileid),
                            child: ClipOval(
                              child: CachedNetworkImage(
                                fit: BoxFit.cover,
                                imageUrl: profilepic,
                                height: 100,
                                width: 100,
                                placeholder: (context, url) =>
                                    const CircularProgressIndicator(),
                                errorWidget: (context, url, error) =>
                                    const Icon(
                                  Icons.error,
                                  color: Colors.white54,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Column(
                            children: [
                              Text(
                                profilefollowers,
                                style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white70),
                              ),
                              const SizedBox(height: 5),
                              const Text(
                                'Seguidores',
                                style: TextStyle(
                                    fontSize: 14, color: Colors.white70),
                              ),
                            ],
                          ),
                        ],
                      ),
                      if (widget.profileid != 'none')
                        if (loadfollow)
                          Container(
                            margin: const EdgeInsets.only(top: 10.0),
                            child: const CircularProgressIndicator(),
                          )
                        else
                          Container(
                            margin: const EdgeInsets.only(top: 5.0),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isfollowing
                                    ? const Color.fromARGB(255, 183, 38, 38)
                                    : const Color.fromARGB(228, 67, 80, 196),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6.0),
                                ),
                              ),
                              onPressed: () {
                                if (isfollowing) {
                                  unfollowuser();
                                } else {
                                  followuser();
                                }
                              },
                              child: Text(
                                isfollowing ? 'Dejar de seguir' : 'Seguir',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      const SizedBox(
                        height: 35,
                      ),
                      // video list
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
