import 'package:kudu/core/design_system/design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'widgets/order_card.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:provider/provider.dart';

import '../../models/home/order_list_data.dart';
import '../../models/search_filter.dart';
import '../../core/images.dart';
import '../../providers/home_provider.dart';
import 'order_details.dart';

class OrderScreen extends StatefulWidget {
  final SearchFilter? searchFilter;
  const OrderScreen({this.searchFilter, super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  OrderListData? products;
  bool loading = false;
  late HomeViewModel provider;

  @override
  initState() {
    super.initState();
    provider = Provider.of<HomeViewModel>(context, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getProducts();
    });
  }

  Future<void> getProducts({String? searchTerm}) async {
    if(mounted){
      setState(() {
        loading = true;
      });
    }
    var provider = Provider.of<HomeViewModel>(context, listen: false);
    products = await provider.fetchOrders(context: context,showLoader: false);
    if(mounted){
      setState(() {
        loading = false;
      });
    }
  }

  String get shippingAddress{
    var location = provider.userData?.location;
    var address = location?.address ?? "";
    var city = location?.city ?? "";
    var state = location?.state ?? "";
    var country = location?.country ?? "";
    var textToReturn = "";
    if(address.isNotEmpty){
      textToReturn += address;
    }
    if(city.isNotEmpty){
      textToReturn += textToReturn.isNotEmpty ? ", $city" : city;
    }
    if(state.isNotEmpty){
      textToReturn += textToReturn.isNotEmpty ? ", $state" : state;
    }
    if(country.isNotEmpty){
      textToReturn += textToReturn.isNotEmpty ? ", $country" : country;
    }
    return textToReturn;
  }

  @override
  Widget build(BuildContext context) {
    final orders = products?.data ?? [];
    if (loading && orders.isEmpty) {
      return const KuduLoader(message: "Loading your orders…");
    }
    return RefreshIndicator(
      color: KuduColors.primary,
      onRefresh: getProducts,
      child: orders.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                KuduIllustratedState(
                  illustration: AppUiImage.illoBag,
                  title: "No orders yet",
                  message:
                      "When you check out, your orders and their delivery progress will appear here.",
                  actionLabel: "Start shopping",
                  onAction: () => const HomeScreenRoute().go(context),
                ),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics()),
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              itemCount: orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, index) {
                final order = orders[index];
                return KuduOrderCard(
                  orderId: order.id,
                  amount: order.totalAmount,
                  currencySymbol: provider.currencySymbol,
                  address: order.shippingAddress,
                  createdAt: order.createdAt,
                  itemCount: order.orderItemsCount,
                  onTap: () => KuduNav.push(
                      context, OrderDetailsScreen(orderId: order.id)),
                );
              },
            ),
    );
  }
}
