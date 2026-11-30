import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:quickli_vendor/app/constants/color_constant.dart';
import 'package:quickli_vendor/app/widgets/text/custom_text.dart';

class AppWebViewPage extends StatefulWidget {
  final String title;
  final String url;
  final String? fallbackContent;

  const AppWebViewPage({
    super.key,
    required this.title,
    required this.url,
    this.fallbackContent,
  });

  @override
  State<AppWebViewPage> createState() => _AppWebViewPageState();
}

class _AppWebViewPageState extends State<AppWebViewPage> {
  InAppWebViewController? _controller;
  Timer? _fallbackTimer;
  bool _isLoading = true;
  bool _hasError = false;
  bool _showingFallback = false;
  double _progress = 0;

  @override
  void initState() {
    super.initState();
    if (widget.fallbackContent != null) {
      _fallbackTimer = Timer(const Duration(seconds: 10), () {
        if (mounted && _isLoading && !_hasError) _showFallback();
      });
    }
  }

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    super.dispose();
  }

  void _showFallback() {
    final content = widget.fallbackContent;
    if (content == null) return;
    _fallbackTimer?.cancel();
    setState(() {
      _isLoading = false;
      _hasError = false;
      _showingFallback = true;
      _progress = 1;
    });
    _controller?.loadData(
      data: content,
      mimeType: 'text/html',
      encoding: 'utf-8',
    );
  }

  void _handleError(String description) {
    if (widget.fallbackContent != null) {
      _showFallback();
      return;
    }
    final message =
        description.toLowerCase().contains('internet') ||
            description.toLowerCase().contains('connection')
        ? 'No internet connection. Please check your network.'
        : 'Failed to load page. Please try again.';
    setState(() {
      _isLoading = false;
      _hasError = true;
      _progress = 0;
    });
    if (mounted) {
      Get.snackbar(
        'Unable to load',
        message,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _retry() {
    _fallbackTimer?.cancel();
    setState(() {
      _isLoading = true;
      _hasError = false;
      _showingFallback = false;
      _progress = 0;
    });
    _controller?.loadUrl(urlRequest: URLRequest(url: WebUri(widget.url)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20.sp,
            color: ColorConstant.qBlack,
          ),
          onPressed: () => Get.back(),
        ),
        title: customText(
          text: widget.title,
          fontSize: 17.sp,
          fontWeight: FontWeight.w600,
        ),
        actions: [
          if (_showingFallback)
            IconButton(
              icon: Icon(Icons.refresh, color: ColorConstant.purpleAccent),
              onPressed: _retry,
              tooltip: 'Try loading from web',
            ),
        ],
      ),
      body: Stack(
        children: [
          InAppWebView(
            initialUrlRequest: URLRequest(url: WebUri(widget.url)),
            initialSettings: InAppWebViewSettings(
              javaScriptEnabled: true,
              domStorageEnabled: true,
              supportZoom: true,
              builtInZoomControls: true,
              displayZoomControls: false,
              mixedContentMode: MixedContentMode.MIXED_CONTENT_ALWAYS_ALLOW,
            ),
            onWebViewCreated: (controller) {
              _controller = controller;
              if (_showingFallback) _showFallback();
            },
            onLoadStart: (_, __) {
              if (!_showingFallback) {
                setState(() {
                  _isLoading = true;
                  _hasError = false;
                });
              }
            },
            onLoadStop: (_, __) {
              _fallbackTimer?.cancel();
              if (!_showingFallback) {
                setState(() {
                  _isLoading = false;
                  _hasError = false;
                  _progress = 1;
                });
              }
            },
            onProgressChanged: (_, progress) {
              if (!_showingFallback) {
                setState(() => _progress = progress / 100);
              }
            },
            onReceivedError: (_, request, error) {
              if (request.isForMainFrame ?? true) {
                _handleError(error.description);
              }
            },
            onReceivedHttpError: (_, request, response) {
              final status = response.statusCode;
              if ((request.isForMainFrame ?? true) &&
                  status != null &&
                  status >= 400) {
                _handleError('HTTP $status');
              }
            },
          ),
          if (_isLoading && !_hasError)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: LinearProgressIndicator(
                value: _progress,
                valueColor: AlwaysStoppedAnimation<Color>(
                  ColorConstant.purpleAccent,
                ),
                backgroundColor: ColorConstant.greyLight,
              ),
            ),
          if (_hasError)
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.wifi_off_rounded,
                      size: 64.sp,
                      color: Colors.grey.shade400,
                    ),
                    SizedBox(height: 16.h),
                    customText(
                      text: 'Unable to load this policy',
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 24.h),
                    ElevatedButton(
                      onPressed: _retry,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorConstant.purpleAccent,
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
