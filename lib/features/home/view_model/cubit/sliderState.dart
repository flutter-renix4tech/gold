// features/home/cubit/slider_state.dart
abstract class SliderState {}

class SliderInitial extends SliderState {}

class SliderLoading extends SliderState {}

class SliderLoaded extends SliderState {
  final List<String> sliders;
  SliderLoaded(this.sliders);
}

class SliderError extends SliderState {
  final String message;
  SliderError(this.message);
}
