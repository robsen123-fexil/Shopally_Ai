import 'dart:core';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopallymobile/core/databasehelper/database_helper.dart';
import 'package:shopallymobile/core/localization/localization_store.dart';
import 'package:shopallymobile/features/saveditem/data/models/product_model.dart';
import 'package:shopallymobile/features/saveditem/domain/entities/product.dart';
import 'package:shopallymobile/features/saveditem/presentation/bloc/bloc/saved_product_bloc.dart';
import 'package:shopallymobile/features/saveditem/presentation/widgets/savedpagewidget/price_alert.dart';
import 'package:shopallymobile/core/constants/const_color.dart';
import 'package:shopallymobile/features/saveditem/presentation/widgets/savedpagewidget/rating.dart';
import 'package:shopallymobile/features/shopping_assistant/domain/entities/product_entity.dart';
import 'package:shopallymobile/features/comparing/presentation/bloc/compare_bloc.dart';
import 'package:shopallymobile/features/comparing/domain/Entity/product_entity.dart'
    as cmp;
import 'package:shopallymobile/features/comparing/domain/Entity/price_entity.dart'
    as cmp;
import 'package:url_launcher/url_launcher.dart';
import 'package:shopallymobile/features/saveditem/data/data_sources/remote_data/remote_datasource_impl.dart';
import 'package:shopallymobile/features/saveditem/data/data_sources/local_data/local_data_source_impl.dart';
import 'package:shopallymobile/features/saveditem/data/repositoriesImpl/saved_item_repositories_impl.dart';

class ProductInfo extends StatefulWidget {
  final String id;
  final String title;
  final double price;
  final int minOrder;
  final double rating;
  final String image;
  final int issaved;
  final List<ProductEntity> compparedItems;
  final ProductEntity item;

  const ProductInfo({
    super.key,
    this.id = '1',
    this.title = 'Product Title',
    this.price = 99.99,
    this.minOrder = 2,
    this.rating = 4.8,
    this.image = 'asset/image/imge1.jpg',
    this.issaved = 0,
    required this.compparedItems,
    required this.item,
  });
  @override
  State<ProductInfo> createState() => _ProductInfoState();
}

class _ProductInfoState extends State<ProductInfo> {
  late Color _iconColor;
  bool isSaved = false;
  void openWebLink(String url) async {
    final Uri uri = Uri.parse(url);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $url';
    }
  }

  @override
  void initState() {
    super.initState();
    _checkIfSaved();
    print("isSaved: $isSaved");
  }

  Future<void> _checkIfSaved() async {
    final exists = await DatabaseHelper().idExists('Saveditems', widget.id);
    if (mounted) {
      setState(() {
        isSaved = exists;
      });
    }
  }

  bool isaddtocompare = false;
  Color compare = Colors.white;

  @override
  Widget build(BuildContext context) {
    _iconColor = isSaved ? Colors.red : Colors.white;

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = MediaQuery.of(context).size.width;
        final isMobile = screenWidth < 600;
        final containerWidth = isMobile ? screenWidth * 0.45 : 300.0;
        final imageHeight = isMobile ? 140.0 : 200.0;
        final imageWidth = containerWidth;
        final titleFontSize = isMobile ? 15.0 : 16.0;
        final priceFontSize = isMobile ? 13.0 : 14.0;
        final minOrderFontSize = isMobile ? 11.0 : 12.0;

        return Center(
          child: Stack(
            children: [
              Container(
                width: containerWidth,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15.0),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [black.withOpacity(0.0), white.withOpacity(0.0)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color.fromARGB(
                        255,
                        137,
                        145,
                        148,
                      ).withOpacity(00),
                      blurRadius: 3.0,
                      spreadRadius: 2.0,
                      offset: const Offset(4, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize
                      .min, // Allow column to shrink-wrap its content
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: imageHeight,
                      width: imageWidth,
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(15.0),
                          topRight: Radius.circular(15.0),
                        ),
                        image: DecorationImage(
                          image: NetworkImage(widget.image),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.zero,
                        child: Padding(
                          padding: EdgeInsets.all(isMobile ? 0.0 : 10.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.title.length > 15
                                    ? '${widget.title.substring(0, 15)}...'
                                    : widget.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: titleFontSize,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(
                                    context,
                                  ).textTheme.bodyLarge?.color,
                                ),
                              ),
                              Row(
                                children: [
                                  // Auto-fetch live price per saved item
                                  BlocProvider<ProductPriceBloc>(
                                    create: (_) => ProductPriceBloc(
                                      remoteDataSource: RemoteDataSourceImpl(),
                                      savedItemsRepository: SavedItemsRepositoryImpl(
                                        localDataSource: ProductLocalDataSourceImpl(),
                                      ),
                                    )..add(FetchProductPrice(widget.id)),
                                    child: BlocConsumer<ProductPriceBloc, ProductPriceState>(
                                      listener: (context, state) {
                                        if (state is ProductPriceError) {
                                          // Show a brief error but keep fallback price visible
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text(state.message),
                                              duration: const Duration(seconds: 2),
                                            ),
                                          );
                                        }
                                      },
                                      builder: (context, state) {
                                        final bool isLoading = state is ProductPriceLoading;
                                        final double displayUsd = state is ProductPriceLoaded
                                            ? state.price.updatedPriceUsd
                                            : widget.price;
                                        final double displayEtb = state is ProductPriceLoaded
                                            ? state.price.updatedPriceEtb
                                            : (widget.price * 160);

                                        return Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              '\$${displayUsd.toStringAsFixed(2)}',
                                              style: TextStyle(
                                                fontSize: priceFontSize,
                                                color: Theme.of(context).textTheme.bodyLarge?.color,
                                              ),
                                            ),
                                            const SizedBox(width: 3),
                                            Text(
                                              '${displayEtb.toStringAsFixed(2)} ETB',
                                              style: TextStyle(
                                                fontSize: priceFontSize,
                                                color: Theme.of(context).textTheme.bodyLarge?.color,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            if (isLoading)
                                              const SizedBox(
                                                width: 14,
                                                height: 14,
                                                child: CircularProgressIndicator(strokeWidth: 2),
                                              ),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                 '${getText("Min. order")} ${widget.minOrder} ${getText("pieces")}' , 
                                style: TextStyle(
                                  fontSize: minOrderFontSize,
                                  color: Theme.of(
                                    context,
                                  ).textTheme.bodyLarge?.color,
                                ),
                              ),
                              Row(
                                children: [
                                  // Icon(Icons.add_shopping_cart),
                                  Text(
                                    'Alibaba',
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).textTheme.bodyLarge?.color,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  Text(
                                    getText('Price Alert'),
                                    style: TextStyle(
                                      fontSize: isMobile ? 12 : 14,
                                      color: Theme.of(
                                        context,
                                      ).textTheme.bodyLarge?.color,
                                    ),
                                  ),
                                  PriceAlert(),
                                ],
                              ),
                              RatingBar(rating: widget.rating, size: 12),

                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                 Colors.yellow.withOpacity(0.9),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8.0),
                                            ),
                                          ),
                                          onPressed: () async {
                                            // Robust launcher: try deeplink first, then fallback to AliExpress search by title
                                            Uri? primary;
                                            final link = widget.item.deeplinkUrl
                                                .trim();
                                            if (link.isNotEmpty) {
                                              primary = Uri.parse(link);
                                            }

                                            Future<bool> tryLaunch(
                                              Uri u,
                                            ) async {
                                              try {
                                                debugPrint(
                                                  'Attempting to launch: $u',
                                                );
                                                final ok = await launchUrl(
                                                  u,
                                                  mode: LaunchMode
                                                      .externalApplication,
                                                );
                                                debugPrint(
                                                  'launchUrl returned: $ok',
                                                );
                                                return ok;
                                              } catch (e) {
                                                debugPrint(
                                                  'launchUrl error for $u -> $e',
                                                );
                                                return false;
                                              }
                                            }

                                            bool launched = false;
                                            if (primary != null) {
                                              launched = await tryLaunch(
                                                primary,
                                              );
                                            }
                                            if (!launched) {
                                              final searchQuery =
                                                  Uri.encodeComponent(
                                                    widget.title,
                                                  );
                                              final fallback = Uri.parse(
                                                'https://www.aliexpress.com/wholesale?SearchText=$searchQuery',
                                              );
                                              launched = await tryLaunch(
                                                fallback,
                                              );
                                            }
                                            if (!launched && mounted) {
                                              showDialog(
                                                context: context,
                                                builder: (ctx) => AlertDialog(
                                                  title: Text(
                                                    getText(
                                                      'Something went wrong',
                                                    ),
                                                  ),
                                                  content: Text(
                                                    getText(
                                                      'Could not open the product link. Please try again later.',
                                                    ),
                                                  ),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () =>
                                                          Navigator.of(
                                                            ctx,
                                                          ).pop(),
                                                      child: Text(
                                                        getText('OK'),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            }
                                          },
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              getText('Buy On AliExpress'),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontSize: isMobile ? 12 : 14,
                                                color: Colors.black,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  // Removed Compare button under Buy On AliExpress per request
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: IconButton(
                  icon: Icon(Icons.add_box, color: compare),
                  onPressed: () {
                    // TODO: Implement delete functionality
                    setState(() {
                      if (!isaddtocompare) {
                        // Enforce a maximum of 4 compared items
                        if (widget.compparedItems.length >= 4) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                getText('You can only compare up to 4 items.'),
                              ),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                          return;
                        }
                        isaddtocompare = true;
                        compare = Colors.blue;
                        widget.compparedItems.add(widget.item);
                      } else {
                        widget.compparedItems.remove(widget.item);
                        isaddtocompare = false;
                        compare = Colors.white;
                      }
                    });
                  },
                ),
              ),
              Positioned(
                top: 90,
                right: 130,
                child: IconButton(
                  icon: Icon(Icons.favorite, color: _iconColor),
                  onPressed: () async {
                    try {
                      final Product product = Product(
                        id: widget.id,
                        title: widget.title,
                        price: widget.price,
                        minOrder: widget.minOrder,
                        rating: widget.rating,
                        imageUrl: widget.image,
                        issaved: isSaved ? 1 : 0,
                        iscompare: 0,
                        deeplinkUrl: widget.item.deeplinkUrl,
                      );
                      print('Product: $product');

                      setState(() {
                        if (isSaved) {
                          isSaved = false;
                          _iconColor = Colors.white;

                          context.read<SavedProductBloc>().add(
                            RemoveProductEvent(widget.id),
                          );
                        } else {
                          isSaved = true;
                          _iconColor = Colors.red;
                          context.read<SavedProductBloc>().add(
                            SaveProductEvent(ProductModel.fromEntity(product)),
                          );
                        }
                      });
                    } catch (e) {
                      // if (kDebugMode) {
                      print(e.toString());
                      // }
                    }
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
