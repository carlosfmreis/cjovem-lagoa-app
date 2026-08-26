import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:jovem_lagoa_app/core/providers/current_card_provider.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';
import 'package:provider/provider.dart';

class CardDetails extends StatefulWidget {
  const CardDetails({super.key});

  @override
  State<CardDetails> createState() => _CardDetailsState();
}

class _CardDetailsState extends State<CardDetails> {
  late Map<String, dynamic> _card;

  @override
  void initState() {
    super.initState();
    _card = Provider.of<CurrentCardProvider>(context, listen: false).data!;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.maxFinite,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.veryLightGray,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Text(
            'Informação sobre o teu cartão:',
            style: AppTextStyle.body(
              color: AppColors.textDarkGray,
              fontWeight: FontWeight.w500,
            ),
          ),
          _CardInfo(
            icon: 'card_person',
            text: _card['name'],
          ),
          _CardInfo(
            icon: 'card_cake',
            text: DateFormat('dd/MM/yyyy')
                .format(DateTime.parse(_card['birthdate'])),
          ),
          _CardInfo(
            icon: 'card_card',
            text: _card['number'].toString(),
          ),
          _CardInfo(
            icon: 'card_clock',
            text:
                'Expira em ${DateFormat('dd/MM/yyyy').format(DateTime.parse(_card['valid_until']))}',
          ),
          _CardInfo(
            icon: 'card_phone',
            text:
                'Contacto de Emergência:\n${_card['emergency_phone'].toString()}',
          ),
        ],
      ),
    );
  }
}

class _CardInfo extends StatelessWidget {
  final String icon;
  final String text;

  const _CardInfo({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: 16,
      children: [
        Image.asset(
          'assets/icons/$icon.png',
          width: 24,
          height: 24,
          fit: BoxFit.contain,
        ),
        Expanded(
          child: Text(
            text,
            style: AppTextStyle.body(color: AppColors.textGray),
          ),
        ),
      ],
    );
  }
}
