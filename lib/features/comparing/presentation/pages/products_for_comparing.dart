import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopallymobile/features/comparing/domain/Entity/product_entity.dart';

import 'package:shopallymobile/features/comparing/presentation/bloc/compare_bloc.dart';
import 'package:shopallymobile/features/comparing/presentation/pages/comparison_result_page.dart';
// import 'package:shopallymobile/features/comparing/presentation/widget/product_card.dart';

import '../widget/error_page.dart';
// import '../widget/recommendation.dart';

class ProductsForComparing extends StatefulWidget {
  const ProductsForComparing({super.key});

  @override
  State<ProductsForComparing> createState() => _ProductsForComparingState();
}

class _ProductsForComparingState extends State<ProductsForComparing> {
  bool _dispatchedFromArgs = false;
  bool _dispatchedFromState = false;
  @override
  Widget build(BuildContext context) {
    // If products are passed via Navigator arguments, use them directly
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is List<ProductEntity> &&
        args.isNotEmpty &&
        !_dispatchedFromArgs) {
      _dispatchedFromArgs = true;
      // Trigger compare immediately; let BlocConsumer render loading and result
      context.read<CompareBloc>().add(CompareProductsEvent(args));
    }

    return BlocConsumer<CompareBloc, CompareState>(
      listener: (context, state) {
        if (state is CompareError) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => ErrorPage(
                message: state.message,
                onDismiss: () {
                  Navigator.of(context).pop();
                },
              ),
            );
          });
        }
      },
      builder: (context, state) {
        return _buildContent(state);
      },
    );
  }

  Widget loadingState() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Theme.of(context).cardColor,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated shopping bag
            RotationTransition(
              turns: AlwaysStoppedAnimation(0.1),
              child: Icon(
                Icons.shopping_bag,
                size: 80,
                color: Color.fromRGBO(255, 211, 0, 1),
              ),
            ),
            SizedBox(height: 20),

            // Loading text with fade animation
            // FadeTransition(
            //   opacity: AlwaysStoppedAnimation(0.7),
            //   child: Text(
            //     getText('Loading ...'),
            //     style: TextStyle(
            //       fontSize: 18,
            //       fontWeight: FontWeight.w500,
            //       color: Colors.grey[600],
            //     ),
            //   ),
            // ),
            // SizedBox(height: 20),

            // Progress bar
            SizedBox(
              width: 200,
              child: LinearProgressIndicator(
                backgroundColor: Theme.of(context).dividerColor.withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(
                  Color.fromRGBO(255, 211, 0, 1),
                ),
                borderRadius: BorderRadius.circular(10),
                minHeight: 6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(CompareState state) {
    if (state is ComparingProductLoaded) {
      if (state.products.isEmpty) {
        return SizedBox.expand(
          child: Center(
            child: Text(
              'Nothing compared',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color:
                    Theme.of(context).textTheme.bodyLarge?.color ??
                    Colors.black,
              ),
            ),
          ),
        );
      }
      if (!_dispatchedFromState) {
        _dispatchedFromState = true;
        context.read<CompareBloc>().add(CompareProductsEvent(state.products));
      }
      return loadingState();
    } else if (state is CompareLoading) {
      return loadingState();
    } else if (state is ComparisonResult) {
      return ComparisonResultPage(comparisonResultEntity: state.comparisons);
    } else if (state is CompareError) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => ErrorPage(
            message: state.message,
            onDismiss: () {
              Navigator.of(context).pop();
            },
          ),
        );
      });
      return Container(); // Empty container behind
    } else if (state is CompareInitial) {
      return SizedBox.expand(
        child: Center(
          child: Text(
            'Nothing compared',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color:
                  Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black,
            ),
          ),
        ),
      );
    } else if (state is ComparisonEmpty) {
      return SizedBox.expand(
        child: Center(
          child: Text(
            'Nothing compared',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color:
                  Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black,
            ),
          ),
        ),
      );
    } else {
      return Container();
    }
  }
}
