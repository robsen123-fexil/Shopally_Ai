part of 'compare_bloc.dart';

@immutable
sealed class CompareEvent {}

class CompareProductsEvent extends CompareEvent {
  final List<ProductEntity> products;
  CompareProductsEvent(this.products);
}