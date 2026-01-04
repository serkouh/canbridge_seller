// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:canbridge_seller/src/presentation/screens/create_gig/create_gig.dart';
import 'package:flutter/material.dart';

import 'package:canbridge_seller/src/data/models/gig_model.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../../data/models/milestone_model.dart';
import '../../../../data/models/sub_service_model.dart';

class GigWidget extends StatefulWidget {
  final GigModel gigDetails;
  final Function updategigs;

  const GigWidget({
    Key? key,
    required this.gigDetails,
    required this.updategigs,
  }) : super(key: key);

  @override
  State<GigWidget> createState() => _GigWidgetState();
}

class _GigWidgetState extends State<GigWidget> {
  final Map<int, bool> _expandedIndex = {};

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      // margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: ColorConstants().borderColor),
      ),
      elevation: 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title and Rating
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Padding(
                      padding: const EdgeInsets.only(top: 16, left: 16),
                      child: Text(
                        widget.gigDetails.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    // Rating row
                    Padding(
                      padding: const EdgeInsets.only(left: 16, top: 4),
                      child: Row(
                        children: [
                          const Text(
                            "5.0",
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 10,
                            ),
                          ),
                          const SizedBox(width: 4),
                          ...List.generate(
                            5,
                            (index) => const Icon(Icons.star,
                                color: Colors.amber, size: 16),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Edit button
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => UpdateGigScreen(
                        initialData: widget.gigDetails,
                        onUpdate: () {
                          // Handle updated gig here (maybe refresh the list)
                          widget.updategigs();
                        },
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 4),
          // Description with hyperlink-style
          Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Text(
                widget.gigDetails.description,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                ),
              )),
          const SizedBox(height: 16),

          // SubServices (like Airport Pickup, Ride Service, etc.)
          ...List.generate(widget.gigDetails.services.length, (index) {
            final subService = widget.gigDetails.services[index];
            final isExpanded = _expandedIndex[index] ?? false;
            print("////////////////////");
            print(subService.category?.name);
            print(subService.title);
            print(subService.category?.type);
            print("......................");
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom:
                      BorderSide(color: ColorConstants().borderColor, width: 1),
                ),
                borderRadius: BorderRadius.circular(0),
              ),
              child: Column(
                children: [
                  InkWell(
                    onTap: () {
                      setState(() {
                        _expandedIndex[index] = !isExpanded;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 14),
                      child: Row(
                        children: [
                          // Custom Icon (you can use Image.asset or an emoji)
                          Image.asset(
                            getIconForService(subService.title ?? ""),
                            width: 22,
                            height: 22,
                            color: ColorConstants().primaryColor,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              subService.title ?? "",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Icon(
                            isExpanded
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (isExpanded)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.vertical(bottom: Radius.circular(12)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            subService.description ?? "",
                            style: TextStyle(
                              color: ColorConstants().Greytext,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Icon(Icons.person,
                                  size: 20, color: Colors.grey[600]),
                              const SizedBox(width: 8),
                              Text(
                                "${subService.passengersCount ?? 0} Passagers",
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.black87,
                                ),
                              ),
                              Spacer(),
                              Text(
                                "Price starting from : ",
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.black87,
                                ),
                              ),
                              Text(
                                "${subService.price ?? 0} C\$",
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "Next step :",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              "Booking confirmation",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                ],
              ),
            );
          }),

          const SizedBox(height: 8),
          // Bottom Total

          Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Total package price starting from: ${widget.gigDetails.totalServicesPrice} C\$",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class SubgigDetails extends StatelessWidget {
  const SubgigDetails({super.key, required this.subServices});
  final ServiceModelbeta subServices;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(
          height: 20,
        ),
        Text(
          "Service",
          style: TextStyle(
              color: ColorConstants().primaryColor,
              fontWeight: FontWeight.w600,
              fontSize: constants.responsiveFontSize14),
        ),
        const SizedBox(
          height: 5,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              subServices.title ?? "",
              style: TextStyle(
                color: ColorConstants().secondaryColor,
                fontWeight: FontWeight.w600,
                fontSize: constants.responsiveFontSize14,
              ),
            ),
            Text(
              "\$ ${subServices.price}",
              style: TextStyle(
                  color: ColorConstants().fifthColor,
                  fontWeight: FontWeight.w600,
                  fontSize: constants.responsiveFontSize14),
            ),
          ],
        ),
        Text(
          subServices.description ?? "",
          style: TextStyle(
              color: ColorConstants().secondaryColor,
              fontSize: constants.responsiveFontSize12),
        ),
        const SizedBox(
          height: 10,
        ),
        Text(
          "Milestone",
          style: TextStyle(
              color: ColorConstants().primaryColor,
              fontWeight: FontWeight.w600,
              fontSize: constants.responsiveFontSize14),
        ),
        const SizedBox(
          height: 5,
        ),
        /* SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: subServices.milestones
                .map((e) => MileStone(milestone: e))
                .toList(),
          ),
        ),*/
        const SizedBox(
          height: 20,
        ),
      ],
    );
  }
}

class MileStone extends StatelessWidget {
  const MileStone({super.key, required this.milestone});
  final MilestoneModel milestone;
  @override
  Widget build(BuildContext context) {
    return /*Column(
//       mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          milestone.title,
          style: TextStyle(
              color: ColorConstants().secondaryColor,
              fontWeight: FontWeight.w600,
              fontSize: constants.responsiveFontSize14),
        ),
        Text(
          milestone.description,
          style: TextStyle(
              color: ColorConstants().secondaryColor,
              fontSize: constants.responsiveFontSize12),
        ),
        const SizedBox(
          height: 10,
        ),
      ],
    )*/
        Container(
      margin: const EdgeInsets.symmetric(vertical: 7.0, horizontal: 10.0),
      width: 270, // Adjust the width of each item based on your needs
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: Offset(0, 3), // changes position of shadow
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7.0, horizontal: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.flag,
                  color: ColorConstants().primaryColor,
                ),
                const SizedBox(width: 10),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(
                        milestone.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        milestone.description, // Add description here
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey
                              .shade600, // Adjust color for better contrast
                        ),
                      ),
                    ])),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
