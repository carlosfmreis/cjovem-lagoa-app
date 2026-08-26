import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/core/utils/snackbar.dart';
import 'package:jovem_lagoa_app/widgets/loader.dart';
import 'package:jovem_lagoa_app/widgets/no_login_top_bar.dart';
import 'package:jovem_lagoa_app/widgets/space.dart';

class RegisterData {
  String? name;
  String? address;
  String? door;
  String? postal1;
  String? postal2;
  DateTime? birthdate;
  String? phone;
  String? email;
  String? emergencyPhone;
  String? cc;
  String? ccControl;
  String? nif;
  PlatformFile? photo;
  PlatformFile? studentCard;
  PlatformFile? ccFile;
  PlatformFile? authFile;
  PlatformFile? consentFile;
}

class NcBasePage extends StatelessWidget {
  final List<Widget> children;
  final Function? onNextPressed;
  final bool isLoading;

  const NcBasePage({
    super.key,
    required this.children,
    this.onNextPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const NoLoginTopBar(
        color: AppColors.red,
        title: 'Formulário de adesão',
        isBlueIcon: true,
      ),
      body: Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        color: AppColors.red,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: MediaQuery.of(context).size.width * 0.1,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const VSpace(space: 24),
                Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.asset(
                      'assets/icons/big-card.png',
                      width: 78,
                    ),
                    const HSpace(
                      space: 16,
                    ),
                    const Column(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ainda não tens',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              'o cartão ',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              'JOVEM+ ?',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  ],
                ),
                const VSpace(space: 48),
                Column(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: children,
                ),
                const VSpace(space: 16),
                onNextPressed == null
                    ? SizedBox.shrink()
                    : Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onTap: () {
                              onNextPressed?.call();
                            },
                            child: Container(
                              width: 55,
                              height: 55,
                              decoration: BoxDecoration(
                                color: AppColors.darkBlue,
                                shape: BoxShape.circle,
                                image: isLoading
                                    ? null
                                    : DecorationImage(
                                        fit: BoxFit.scaleDown,
                                        scale: 1.5,
                                        image: AssetImage(
                                          'assets/icons/right-arrow.png',
                                        ),
                                      ),
                              ),
                              child: isLoading
                                  ? Center(
                                      child: Loader(
                                        size: 25,
                                        color: Colors.white,
                                      ),
                                    )
                                  : SizedBox.shrink(),
                            ),
                          ),
                        ],
                      ),
                onNextPressed == null
                    ? SizedBox.shrink()
                    : const VSpace(space: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ChooseFileButton extends StatefulWidget {
  final Function(PlatformFile? file) onFileSelected;

  const ChooseFileButton({
    super.key,
    required this.onFileSelected,
  });

  @override
  State<ChooseFileButton> createState() => _ChooseFileButtonState();
}

class _ChooseFileButtonState extends State<ChooseFileButton> {
  BuildContext? _buildContext;

  Future<void> _pick() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.image,
    );
    final PlatformFile? file = result?.files.first;
    if (file != null) {
      if (file.size <= 5242880) {
        widget.onFileSelected(file);
      } else {
        SnackbarUtils.showSnackbar(
          context: _buildContext!,
          message: 'O ficheiro selecionado excede os 5MB.',
        );
      }
    } else {
      widget.onFileSelected(file);
    }
  }

  @override
  Widget build(BuildContext context) {
    _buildContext = context;
    return ElevatedButton(
      onPressed: () {
        _pick();
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.darkBlue,
      ),
      child: Text(
        'Escolher ficheiro',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
          fontSize: 17,
        ),
      ),
    );
  }
}
