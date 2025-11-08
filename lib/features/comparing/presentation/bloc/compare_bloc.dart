import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:shopallymobile/features/comparing/domain/Entity/comparison_result_entity.dart';
import 'package:shopallymobile/features/comparing/domain/usecases/compare_products_usecase.dart';
import 'package:shopallymobile/features/comparing/domain/Entity/product_entity.dart';

part 'compare_event.dart';
part 'compare_state.dart';

class CompareBloc extends Bloc<CompareEvent, CompareState> {
  final CompareProductsUseCase compareProductsUseCase;
  CompareBloc({
    required this.compareProductsUseCase,
  }) : super(CompareInitial()) {
    on<CompareProductsEvent>((event, emit) async {
      emit(CompareLoading());
      final result = await compareProductsUseCase(event.products);
      result.fold(
        (failure) {
          emit(CompareError(failure.message));
        },
        (comparison) {
          emit(ComparisonResult(comparison));
        },
      );
    });
  }
}

