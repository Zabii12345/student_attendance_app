import 'package:flutter/material.dart';

class CustomButton extends StatefulWidget {
  final String text;
  final Future<void> Function() onPressed;
  final bool isOutlined;
  final Color? textColor,backgroundColor;
  final double? fontSize;

  const CustomButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.isOutlined = false,
    this.backgroundColor,
    this.textColor,
    this.fontSize

  }) : super(key: key);

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  bool _isLoading = false; // FIX: now it's a state variable

  void _handlePress() async {
    if (_isLoading) return; // prevent double-taps
    setState(() => _isLoading = true);

    try {
      await widget.onPressed(); // run login/signup
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handlePress,
        style: ElevatedButton.styleFrom(
          backgroundColor: widget.backgroundColor ?? (widget.isOutlined ? Colors.white : Colors.black),
          foregroundColor: widget.textColor ?? (widget.isOutlined ? Colors.black : Colors.white),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle:  TextStyle(fontSize: widget.fontSize ?? 18, fontWeight: FontWeight.bold),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: widget.isOutlined
                ? const BorderSide(color: Colors.black, width: 1.5)
                : BorderSide.none,
          ),
          elevation: widget.isOutlined ? 0 : 5,
        ),
        child: _isLoading
            ? const SizedBox(
          height: 22,
          width: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        )
            : Text(widget.text),
      ),
    );
  }
}
