import 'dart:developer';

import 'package:canbridge_seller/src/data/models/order_details.dart';
import 'package:canbridge_seller/src/presentation/screens/calender/calender_events.dart';
import 'package:canbridge_seller/src/presentation/widgets/contact.dart';

import '/src/presentation/screens/order_details/widgets/subservices.dart';
import '/src/presentation/screens/order_details/widgets/summary.dart';
import '/src/presentation/screens/work_calender/work_calender.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../widgets/cover.dart';
import '../../widgets/heading.dart';
import '../../widgets/text_button.dart';
import '../confirm_order/confirm_order.dart';
import 'widgets/contract_document.dart';

class OrdersDetailsScreen extends StatefulWidget {
  const OrdersDetailsScreen({super.key});

  static const routeName = "/Order-Details-Screen";

  @override
  State<OrdersDetailsScreen> createState() => _OrdersDetailsScreenState();
}

class _OrdersDetailsScreenState extends State<OrdersDetailsScreen> {
  bool? isChecked = false;
  String date = DateTime.now().toString().split(" ")[0];

  @override
  Widget build(BuildContext context) {
    OrdersDetails? ordersDetails =
        ModalRoute.of(context)?.settings.arguments as OrdersDetails?;
    return Scaffold(
        resizeToAvoidBottomInset: true,
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: NewMissionWidget(
          order: ordersDetails!,
        ),
        backgroundColor: ColorConstants().screenColor,
        body: CoverWidget(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.all(constants.responsivePadding20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Container(
                          padding:
                              EdgeInsets.all(constants.responsivePadding10),
                          decoration: BoxDecoration(
                              color: ColorConstants().secondaryColor,
                              shape: BoxShape.circle),
                          child: Icon(
                            Icons.arrow_back,
                            color: ColorConstants().screenColor,
                          ),
                        ),
                      ),
                      HeadingWidget(
                        title: 'Order Details',
                        color: ColorConstants().secondaryColor,
                      ),
                      const SizedBox()
                    ],
                  ),
                ),
                ContactWidget(client: ordersDetails.customer!),
                SummaryWidget(
                  ordersDetails: ordersDetails,
                ),
                /*for (var subServices in ordersDetails.subServices!)
                  SubServicesWidget(
                    orderId: ordersDetails.id.toString(),
                    subServices: subServices,
                  ),*/
                SubServiceOverview(
                  id: ordersDetails.id?.toString() ?? '0',
                  subServices: ordersDetails.subServices ?? [],
                ),
                /* Container(
                  width: MediaQuery.of(context).size.width,
                  margin: EdgeInsets.only(
                      left: constants.responsivePadding20,
                      right: constants.responsivePadding20,
                      top: constants.responsivePadding10,
                      bottom: constants.responsivePadding10),
                  padding: EdgeInsets.all(constants.responsivePadding20),
                  decoration: BoxDecoration(
                      color: ColorConstants().screenColor,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                            offset: const Offset(0, 0),
                            blurRadius: 9,
                            spreadRadius: 1,
                            color: ColorConstants()
                                .secondaryColor
                                .withOpacity(0.25))
                      ]),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Validate Milestone",
                        style: TextStyle(
                            fontSize: constants.responsiveFontSize18,
                            fontWeight: FontWeight.w600,
                            color: ColorConstants().primaryColor),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Text(
                        "Are you sure you want to mark this milestone as complete?",
                        style: TextStyle(
                          fontSize: constants.responsiveFontSize14,
                        ),
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),*/
                /*Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: MediaQuery.of(context).size.width * 0.5,
                      padding: EdgeInsets.all(constants.responsivePadding10),
                      margin: EdgeInsets.only(
                          left: constants.responsivePadding20,
                          bottom: constants.responsivePadding20),
                      decoration: BoxDecoration(
                        color: ColorConstants().secondaryColor.withOpacity(0.1),
                        border: Border(
                          bottom: BorderSide(
                            color: ColorConstants().primaryColor,
                          ),
                        ),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(10),
                          topRight: Radius.circular(10),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Date",
                            style: TextStyle(
                                color: ColorConstants().primaryColor,
                                fontSize: constants.responsiveFontSize17,
                                fontWeight: FontWeight.w400),
                          ),
                          Text(
                            date,
                            style: TextStyle(
                                color: ColorConstants().secondaryColor,
                                fontSize: constants.responsiveFontSize24,
                                fontWeight: FontWeight.w400),
                          ),
                        ],
                      ),
                    ),
                    TextButtonWidget(
                      buttonWidth: MediaQuery.of(context).size.width * 0.35,
                      function: () {
                        navigatorKey.currentState
                            ?.pushNamed(WorkCalenderScreen.routeName);
                      },
                      text: "View Calender",
                      fontSize: constants.responsiveFontSize14,
                      padding: constants.responsivePadding10,
                      hasShadow: false,
                      isFilled: true,
                      buttonColor: ColorConstants().primaryColor,
                    ),
                  ],
                ),
                Container(
                  margin: EdgeInsets.only(
                      left: constants.responsivePadding20,
                      right: constants.responsivePadding20),
                  decoration: BoxDecoration(boxShadow: [
                    BoxShadow(
                        offset: const Offset(0, 6),
                        blurRadius: 6,
                        color:
                            ColorConstants().secondaryColor.withOpacity(0.25))
                  ]),
                  child: SfDateRangePicker(
                    backgroundColor: ColorConstants().screenColor,
                    selectionColor: ColorConstants().primaryColor,
                    onSelectionChanged: (arg) {
                      if (arg.value is DateTime) {
                        log("${arg.value}");

                        date = arg.value.toString().split(" ")[0];
                        setState(() {});
                      }
                    },
                    selectionMode: DateRangePickerSelectionMode.single,
                    initialSelectedRange: PickerDateRange(
                        DateTime.now().subtract(const Duration(days: 4)),
                        DateTime.now().add(const Duration(days: 3))),
                  ),
                ),*/
                SizedBox(
                  height: 20,
                ),
                Center(
                  child: Text(
                    "Calender overview",
                    style: TextStyle(
                      color: ColorConstants().primaryColor,
                      fontSize: constants.responsiveFontSize18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(
                  height: 10,
                ),
                CalendarWithEvents(
                  onGetMilestones: (mielstones) {},
                ),
                const SizedBox(
                  height: 20,
                ),
                /*
                Center(
                  child: TextButtonWidget(
                    buttonWidth: MediaQuery.of(context).size.width * 0.35,
                    function: () {
                      navigatorKey.currentState
                          ?.pushNamed(ConfirmOrderScreen.routeName);
                    },
                    text: "Confirm",
                    fontSize: constants.responsiveFontSize14,
                    padding: constants.responsivePadding15,
                    hasShadow: false,
                    isFilled: true,
                    buttonColor: ColorConstants().primaryColor,
                  ),
                ),*/
                const SizedBox(
                  height: 100,
                )
              ],
            ),
          ),
        ));
  }
}
