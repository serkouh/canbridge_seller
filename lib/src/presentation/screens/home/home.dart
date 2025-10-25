import 'package:canbridge_seller/src/core/questions.dart';
import 'package:canbridge_seller/src/data/repository/api_repository.dart';
import 'package:canbridge_seller/src/data/repository_impl/api_repository_impl.dart';
import 'package:canbridge_seller/src/domain/services_impl/gig_services_impl.dart';
import 'package:canbridge_seller/src/presentation/screens/create_gig/widgets/create_sub_service.dart';

import '/main.dart';
import '/src/presentation/screens/home/widgets/gig.dart';
import '/src/presentation/widgets/cover.dart';
import '/src/presentation/widgets/heading.dart';
import '/src/presentation/widgets/text_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../../core/color_constants.dart';
import '../../widgets/drawer/drawer.dart';
import '../../widgets/overlay_loading.dart';
import '../create_gig/create_gig.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({super.key});

  static const routeName = "/Home-Screen";

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GigServicesImpl gigServices =
      GigServicesImpl(apiRepository: ApiRepositoryImpl());

  String tab = "Home";
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchGigs(); // Load gigs when screen initializes
  }

  Future<void> fetchGigs() async {
    setState(() {
      isLoading = true;
    });
    try {
      await gigServices.getGigs();
      await gigServices.getGigCategories();
    } catch (e) {
      // Handle error if necessary
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  updateTab(String newTab) {
    setState(() {
      tab = newTab;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      key: _scaffoldKey,
      backgroundColor: ColorConstants().screenColor,
      body: OverlayLoadingWidget(
        child: CoverWidget(
          child: RefreshIndicator(
            onRefresh: fetchGigs, // Pull to refresh feature
            child: isLoading
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 200),
                      child: CircularProgressIndicator(),
                    ),
                  )
                : SingleChildScrollView(
                    physics: AlwaysScrollableScrollPhysics(),
                    child: Container(
                      margin: EdgeInsets.all(constants.responsivePadding20),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              InkWell(
                                onTap: () {
                                  _scaffoldKey.currentState?.openDrawer();
                                },
                                child: SvgPicture.asset(
                                    "assets/svgs/menu_icon.svg"),
                              ),
                              HeadingWidget(
                                title: "My Services",
                                color: ColorConstants().secondaryColor,
                              ),
                              QuestionMarkFAB(),
                            ],
                          ),
                          const SizedBox(height: 20),
                          constants.gigs.isEmpty
                              ? Container(
                                  height:
                                      MediaQuery.of(context).size.height * 0.7,
                                  alignment: Alignment.center,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                        "assets/images/no data.png",
                                        width: 150,
                                      ),
                                      const SizedBox(height: 20),
                                      Padding(
                                        padding: const EdgeInsets.all(20),
                                        child: Text(
                                          "No service packages available.",
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.black,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : Column(
                                  children: List.generate(constants.gigs.length,
                                      (index) {
                                    return GigWidget(
                                      updategigs: fetchGigs,
                                      gigDetails: constants.gigs[index],
                                    );
                                  }),
                                ),
                          SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 300),
          child: OutlinedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => CreateGigScreen(
                    updategigs: () {
                      fetchGigs();
                    },
                    maindata: null,
                  ),
                ),
              );
            },
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              side: BorderSide(color: Colors.blue, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Add new',
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(width: 10),
                Icon(Icons.add, color: Colors.blue),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
