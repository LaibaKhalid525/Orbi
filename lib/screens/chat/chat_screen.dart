// Flutter Web — embeds the React D-ID chatbot as an inline iframe.
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
// ignore: avoid_web_libraries_in_flutter
import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/settings_provider.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  // Track which tones already have a registered view factory
  static final Set<String> _registeredTones = {};

  String _viewType(String tone) => 'orbi-chat-$tone';

  void _ensureRegistered(String tone) {
    if (_registeredTones.contains(tone)) return;
    _registeredTones.add(tone);
    ui_web.platformViewRegistry.registerViewFactory(
      _viewType(tone),
      (int viewId) => html.IFrameElement()
        ..src = 'http://localhost:3000?tone=${Uri.encodeComponent(tone)}'
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%'
        ..allow = 'microphone; camera; autoplay; clipboard-read; clipboard-write'
        ..allowFullscreen = true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tone = context.watch<SettingsProvider>().tone;
    _ensureRegistered(tone);
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A1A),
      body: HtmlElementView(viewType: _viewType(tone)),
    );
  }
}
