import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/story_provider.dart';

class StoryCard extends StatelessWidget {
  const StoryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<StoryProvider>(
      builder: (context, provider, _) {
        return AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_stories, color: const Color(0xFF6C3FB6), size: 22),
                    const SizedBox(width: 8),
                    Text(
                      'Pip and the Whispering Woods',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF6C3FB6),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Once upon a time, a clever little robot named Pip lost his shiny blue gear in the Whispering Woods...',
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: const Color(0xFF444444),
                  ),
                ),
                const SizedBox(height: 16),
                _buildPlayButton(context, provider),
                if (provider.hasError) _buildErrorRow(provider),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPlayButton(BuildContext context, StoryProvider provider) {
    if (provider.isPlaying) {
      return _buildListeningIndicator();
    }
    if (provider.isLoading) {
      return _buildLoadingIndicator();
    }
    if (provider.isCompleted) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: provider.isIdle || provider.hasError ? () => provider.playStory() : null,
        icon: Icon(
          provider.hasError ? Icons.refresh : Icons.play_circle_fill,
          color: Colors.white,
          size: 22,
        ),
        label: Text(
          provider.hasError ? 'Try Again' : 'Read Me a Story',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFF8C42),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 3,
        ),
      ),
    );
  }

  Widget _buildListeningIndicator() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0E6FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildWaveBar(0.3),
          _buildWaveBar(0.5),
          _buildWaveBar(0.7),
          _buildWaveBar(0.5),
          _buildWaveBar(0.3),
          const SizedBox(width: 10),
          const Text(
            'Listening...',
            style: TextStyle(
              color: Color(0xFF6C3FB6),
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaveBar(double heightFactor) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      width: 4,
      height: 20 * heightFactor,
      decoration: BoxDecoration(
        color: const Color(0xFF6C3FB6),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: const Color(0xFFFF8C42),
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'Getting story ready...',
            style: TextStyle(
              color: Color(0xFF888888),
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorRow(StoryProvider provider) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Color(0xFFE57373), size: 16),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              provider.errorMessage ?? 'Something went wrong.',
              style: const TextStyle(color: Color(0xFFE57373), fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
