import 'package:flutter/material.dart';

import '../../../../core/const/color_const.dart';

class UploadingWidget extends StatelessWidget {
  const UploadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            spacing: 12.0,
            children: [
              Container(
                padding: const EdgeInsets.all(12.0),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ColorsConst.indigo.withValues(alpha: 0.15),
                ),
                child: const Icon(
                  Icons.file_upload_outlined,
                  color: ColorsConst.indigo,
                ),
              ),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12.0,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Uploading...",
                      style: TextStyle(
                        color: ColorsConst.textDarkBlack,
                        fontWeight: FontWeight.bold,
                        fontSize: 16.0,
                      ),
                    ),
                    LinearProgressIndicator(color: ColorsConst.indigo),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
