import 'package:datas_collection/core/shared/theme/style.dart';
import 'package:flutter/material.dart';

class EmptyState extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String? message;
  final String? image;
  final String? actionLabel;
  final VoidCallback? onAction;
  const EmptyState({
    super.key,
    this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.image,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // icon
            if (icon != null) Icon(icon, size: 80, color: Colors.grey),
            //image
            if (image != null) Image.asset(image!, width: 180),
            const SizedBox(height: 20),
            //title
            Text(title, textAlign: TextAlign.center, style: titleStyle),
            // message
            if(message !=null) ...[
              const SizedBox(height: 8,),
              Text(message!,
              textAlign: TextAlign.center,style: const TextStyle(color: Colors.grey,fontSize: 14),),

              if(actionLabel != null && onAction != null)...[
                const SizedBox(height: 20,),

                  ElevatedButton(onPressed: onAction, child: Text(actionLabel!)),
              ]
            ]
          ],
        ),
      ),
    );
  }
}
