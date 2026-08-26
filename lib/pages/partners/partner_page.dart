import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:jovem_lagoa_app/core/data/constants.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';
import 'package:jovem_lagoa_app/pages/base_page.dart';
import 'package:jovem_lagoa_app/widgets/page_end.dart';
import 'package:jovem_lagoa_app/widgets/space.dart';

class PartnerPage extends StatefulWidget {
  final Map<String, dynamic> data;
  final Function onBack;
  final Function onConditions;

  const PartnerPage({
    super.key,
    required this.data,
    required this.onBack,
    required this.onConditions,
  });

  @override
  State<PartnerPage> createState() => _PartnerPageState();
}

class _PartnerPageState extends State<PartnerPage> {
  late final LatLng _location;

  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _location = LatLng(
        double.parse(widget.data['lat']), double.parse(widget.data['lng']));
    _markers.add(
      Marker(
        markerId: MarkerId(_location.toString()),
        position: _location,
        icon: BitmapDescriptor.defaultMarker,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BasePage(
      backgroundColor: Colors.white,
      withScroll: true,
      child: Column(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const VSpace(space: 16),
          Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      widget.onBack();
                    },
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        image: DecorationImage(
                          image: AssetImage('assets/icons/back.png'),
                        ),
                      ),
                    ),
                  ),
                  const HSpace(space: 16),
                  Text(
                    'Parceiro',
                    style: AppTextStyle.pageTitle(
                      color: AppColors.textDarkGray,
                    ),
                  ),
                ],
              ),
              if (widget.data['conditions'] != null &&
                  widget.data['conditions'].toString() != '' &&
                  widget.data['conditions'].toString() != 'Sem condições.')
                ElevatedButton(
                  onPressed: () {
                    widget.onConditions();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green,
                    padding: EdgeInsets.zero,
                    fixedSize: const Size(126, 32),
                    minimumSize: const Size(126, 32),
                  ),
                  child: const Text(
                    'Condições',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          const VSpace(space: 16),
          Row(
            mainAxisSize: MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    fit: BoxFit.cover,
                    image:
                        NetworkImage('$storageBaseUrl/${widget.data['photo']}'),
                  ),
                ),
              ),
              const HSpace(space: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.data['name'],
                      style: AppTextStyle.body(
                        fontWeight: FontWeight.w500,
                        color: AppColors.textDarkGray,
                      ),
                    ),
                    const VSpace(space: 16),
                    Text(
                      widget.data['discount'],
                      style: AppTextStyle.body(
                        color: AppColors.textGray,
                      ),
                    ),
                    const VSpace(space: 16),
                    Text(
                      widget.data['address'],
                      style: AppTextStyle.body(
                        color: AppColors.textGray,
                      ),
                    ),
                    const VSpace(space: 16),
                    Text(
                      'Tlf: ${widget.data['phone']}',
                      style: AppTextStyle.body(
                        color: AppColors.textGray,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const VSpace(space: 16),
          SizedBox(
            width: double.maxFinite,
            height: 486,
            child: GoogleMap(
              mapToolbarEnabled: false,
              myLocationButtonEnabled: false,
              initialCameraPosition: CameraPosition(
                target: _location,
                zoom: 19.0,
              ),
              markers: _markers,
            ),
          ),
          const PageEnd(),
        ],
      ),
    );
  }
}
