import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import '../theme/vv2/vv2_tokens.dart';
import '../theme/vv2/vv_icons.dart';

class OfflineBanner extends StatefulWidget {
  final Widget child;
  const OfflineBanner({super.key, required this.child});

  @override
  State<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends State<OfflineBanner>
    with SingleTickerProviderStateMixin {
  bool _isOffline = false;
  late StreamSubscription<List<ConnectivityResult>> _sub;
  late AnimationController _animCtrl;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));

    _sub = Connectivity().onConnectivityChanged.listen(_onConnectivityChanged);
    // Verifica estado inicial
    Connectivity().checkConnectivity().then((results) {
      _onConnectivityChanged(results);
    });
  }

  void _onConnectivityChanged(List<ConnectivityResult> results) {
    final offline = results.every((r) => r == ConnectivityResult.none);
    if (offline == _isOffline) return;
    setState(() => _isOffline = offline);
    if (offline) {
      _animCtrl.forward();
    } else {
      _animCtrl.reverse();
    }
  }

  @override
  void dispose() {
    _sub.cancel();
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SlideTransition(
            position: _slideAnim,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  Vv2.gutter,
                  8,
                  Vv2.gutter,
                  0,
                ),
                child: Semantics(
                  liveRegion: true,
                  child: Material(
                    color: const Color(0xFFFFF1CC),
                    elevation: 2,
                    shadowColor: const Color(0x33000000),
                    borderRadius: BorderRadius.circular(Vv2.rCard),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          const VvIcon(
                            VvFn.offline,
                            size: 20,
                            color: Color(0xFF7A4B00),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Sem conexão. Verifique sua internet.',
                              style: Vv2.t(
                                14,
                                20,
                                700,
                                color: const Color(0xFF5C3A00),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
