import 'package:kudu/core/design_system/design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:kudu/core/images.dart';
import 'package:kudu/core/extensions.dart';
import 'package:kudu/core/shared_widgets/app_image.dart';
import 'package:provider/provider.dart';

import '../../models/advert/advert_model.dart';
import '../../core/constants.dart';
import '../../core/images.dart';
import '../../providers/home_provider.dart';
import '../product_search/screen.dart';
import 'create_advert_screen.dart';

class AdvertsScreen extends StatefulWidget {
  const AdvertsScreen({super.key});

  @override
  State<AdvertsScreen> createState() => _AdvertsScreenState();
}

class _AdvertsScreenState extends State<AdvertsScreen> {
  var searchController = TextEditingController();
  List<AdvertData> adverts = [];
  bool loading = false;

  @override
  initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      searchController.text = Provider.of<HomeViewModel>(context, listen: false).searchValue;
      loadAdverts(force: true);
    });
  }

  Future<void> loadAdverts({bool force = false,bool showLoader = true}) async {
    final model = Provider.of<HomeViewModel>(context,listen: false);
    var response = await model.fetchUserAdverts(context: context,force: force,showLoader: showLoader);
    adverts = response?.data ?? [];
    if(mounted){
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (c,result){
        Provider.of<HomeViewModel>(context, listen: false).searchValue = "";
      },
      child: GestureDetector(
        onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
        child: RefreshIndicator(
          onRefresh: () async {
            await loadAdverts(force: true,showLoader: false);
          },
          child: Scaffold(
        backgroundColor: KuduColors.cream,
            appBar: KuduAppBar(
        title: "Adverts",
        onBack: (){
                  Navigator.of(context).pop();
                  Provider.of<HomeViewModel>(context, listen: false).searchValue = "";
                },
        bottom: SearchBarWithFilter(controller: searchController,onChanged: (s){
                if(mounted){
                  setState(() {

                  });
                }
              },hint: "Search Available Adverts",),
      ),
            body: SafeArea(
                minimum: const EdgeInsets.fromLTRB(UiConstant.horizontalPadding, 24, UiConstant.horizontalPadding, 10),
                child: Builder(
                  builder: (context) {
                    if(adverts.isEmpty && !loading){
                      return SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: KuduIllustratedState(
                          illustration: AppUiImage.illoStore,
                          title: "No adverts yet",
                          message: "Promote a product to reach more buyers across KuduMart.",
                          actionLabel: "Create an advert",
                          onAction: () async {
                            await KuduNav.push(context, const CreateAdvertScreen());
                            loadAdverts(force: true, showLoader: false);
                          },
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: adverts.length,
                      itemBuilder: (context, index){
                        var advert = adverts[index];

                        if(searchController.text.isNotEmpty){
                          if(!(advert.title ?? "").toLowerCase().contains(searchController.text.toLowerCase())){
                            return const SizedBox();
                          }
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppImage(
                                  imgUrl: advert.mediaUrl ?? "",
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                  radius: 10,
                                ),
                                10.width,
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        advert.title ?? "",
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: KuduColors.ink,
                                        ),
                                      ),
                                      5.height,
                                      const Text(
                                        "Status",
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: KuduColors.ink,
                                        ),
                                      ),
                                      Text(
                                        advert.status?.toLowerCase().trim() == "pending" ? "Pending (Awaiting admin approval)" : advert.status?.capitalizeFirst ?? "Unknown Status",
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                          color: KuduColors.ink,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const Text(
                                        "Description",
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: KuduColors.ink,
                                        ),
                                      ),
                                      Text(
                                        advert.description ?? "No Description",
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                          color: KuduColors.ink,
                                        ),
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      10.height,
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            InkWell(
                              onTap: () async {
                                await KuduNav.push(context, CreateAdvertScreen(dataToEdit: advert));
                                loadAdverts(force: true,showLoader: false);
                              },
                              child: const SizedBox(
                                height: 40,
                                width: double.infinity,
                                child: Center(
                                  child: Text(
                                    "Edit Advert",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: KuduColors.ink,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const Divider(),
                          ],
                        );
                      },
                    );
                  },
                )),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () async {
                await KuduNav.push(context, const CreateAdvertScreen());
                loadAdverts(force: true,showLoader: false);
              },
              icon: const Icon(Icons.campaign_outlined),
              label: Text("New advert",
                  style: KuduTypography.labelLarge.copyWith(color: Colors.white)),
            ),
          ),
        ),
      ),
    );
  }
}
