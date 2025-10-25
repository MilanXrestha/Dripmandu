import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:quick_cart/features/customer/shorts/presentation/widgets/shorts_error_widget.dart';
import '../../../../../core/di/injection_container.dart' as di;
import '../bloc/downloads/download_bloc.dart';
import '../bloc/shorts/shorts_bloc.dart';
import '../bloc/shorts/shorts_event.dart';
import '../bloc/shorts/shorts_state.dart';
import '../widgets/shorts_video_player.dart';

/// Main shorts feed screen with vertical swipe navigation
/// Implements infinite scroll with pre-caching for smooth playback
class ShortsScreen extends StatefulWidget {
  final bool isActiveTab;

  const ShortsScreen({
    Key? key,
    this.isActiveTab = false,
  }) : super(key: key);

  @override
  State<ShortsScreen> createState() => _ShortsScreenState();
}

class _ShortsScreenState extends State<ShortsScreen>
    with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {

  @override
  bool get wantKeepAlive => true;

  late final PageController _pageController;
  late final ShortsBloc _shortsBloc;
  late final DownloadBloc _downloadBloc;
  int _currentIndex = 0;
  bool _isAppInForeground = true;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _shortsBloc = context.read<ShortsBloc>();
    _downloadBloc = di.sl<DownloadBloc>();

    WidgetsBinding.instance.addObserver(this);

    // Listen to download snackbar messages
    _downloadBloc.snackbarStream.listen((message) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    // Pause playback when app goes to background
    setState(() {
      _isAppInForeground = state == AppLifecycleState.resumed;
    });
  }

  /// Handles page changes for pre-caching and pagination
  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });

    // Notify bloc for video pre-caching
    _shortsBloc.add(ShortsPageChangedEvent(index));

    // Trigger pagination when approaching end
    final state = _shortsBloc.state;
    if (index >= state.shorts.length - 5 && !state.hasReachedMax) {
      _shortsBloc.add(const ShortsLoadMoreEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _shortsBloc),
        BlocProvider.value(value: _downloadBloc),
      ],
      child: Scaffold(
        backgroundColor: Colors.black,
        body: BlocBuilder<ShortsBloc, ShortsState>(
          builder: (context, state) {
            // Error state with empty list
            if (state.status == ShortsStatus.error && state.shorts.isEmpty) {
              return ShortsErrorWidget(
                message: state.errorMessage ?? 'Failed to load shorts',
                onRetry: () => _shortsBloc.add(const ShortsLoadEvent()),
              );
            }

            // Initial loading state
            if (state.shorts.isEmpty && state.status == ShortsStatus.loading) {
              return Center(
                child: CircularProgressIndicator(
                  color: Colors.white.withOpacity(0.7),
                  strokeWidth: 2,
                ),
              );
            }

            // Empty state
            if (state.shorts.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.play_circle_outline,
                      size: 80.sp,
                      color: Colors.white54,
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'No shorts available',
                      style: TextStyle(color: Colors.white70, fontSize: 16.sp),
                    ),
                  ],
                ),
              );
            }

            // Vertical scrolling shorts feed
            return PageView.builder(
              controller: _pageController,
              scrollDirection: Axis.vertical,
              onPageChanged: _onPageChanged,
              itemCount: state.shorts.length,
              itemBuilder: (context, index) {
                final shouldPlay = widget.isActiveTab &&
                    _isAppInForeground &&
                    index == _currentIndex;

                return ShortsVideoPlayer(
                  key: ValueKey('short_${state.shorts[index].id}'),
                  short: state.shorts[index],
                  isCurrentPage: index == _currentIndex,
                  shouldPlay: shouldPlay,
                );
              },
            );
          },
        ),
      ),
    );
  }
}