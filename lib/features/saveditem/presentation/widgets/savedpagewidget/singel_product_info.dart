import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopallymobile/core/localization/localization_store.dart';
import 'package:shopallymobile/features/saveditem/presentation/bloc/bloc/saved_product_bloc.dart';
import 'package:shopallymobile/features/saveditem/presentation/widgets/savedpagewidget/price_alert.dart';
import 'package:shopallymobile/core/constants/const_color.dart';
import 'package:shopallymobile/features/saveditem/presentation/widgets/savedpagewidget/rating.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shopallymobile/features/saveditem/data/data_sources/remote_data/remote_datasource_impl.dart';
import 'package:shopallymobile/features/saveditem/data/data_sources/local_data/local_data_source_impl.dart';
import 'package:shopallymobile/features/saveditem/data/repositoriesImpl/saved_item_repositories_impl.dart';

class SingleProductInfo extends StatefulWidget {
  const SingleProductInfo({
    super.key,
    required this.id,
    required this.title,
    required this.price,
    required this.minOrder,
    required this.rating,
    required this.image,
    this.deeplinkUrl,
  });
  final String id;
  final String title;
  final double price;
  final int minOrder;
  final double rating;
  final String image;
  final String? deeplinkUrl;

  @override
  State<SingleProductInfo> createState() => _SingleProductInfoState();
}

class _SingleProductInfoState extends State<SingleProductInfo> {
  @override
  Widget build(BuildContext context) {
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
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(15.0),
                          topRight: Radius.circular(15.0),
                        ),
                        image: DecorationImage(
                          image: CachedNetworkImageProvider(widget.image),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Expanded(
                      // child: SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.all(isMobile ? 0.0 : 10.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.title,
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
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  // Scoped provider for live price fetching
                                  BlocProvider<ProductPriceBloc>(
                                    create: (_) => ProductPriceBloc(
                                      remoteDataSource: RemoteDataSourceImpl(),
                                      savedItemsRepository: SavedItemsRepositoryImpl(
                                        localDataSource: ProductLocalDataSourceImpl(),
                                      ),
                                    ),
                                    child: BlocConsumer<ProductPriceBloc, ProductPriceState>(
                                      listener: (context, state) {
                                        if (state is ProductPriceError) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text(state.message)),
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
                                                color: Theme.of(
                                                  context,
                                                ).textTheme.bodyLarge?.color,
                                              ),
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              '${displayEtb.toStringAsFixed(2)} ETB',
                                              style: TextStyle(
                                                fontSize: priceFontSize,
                                                color: Theme.of(
                                                  context,
                                                ).textTheme.bodyLarge?.color,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            IconButton(
                                              tooltip: getText('Refresh price'),
                                              onPressed: isLoading
                                                  ? null
                                                  : () {
                                                      context.read<ProductPriceBloc>().add(
                                                            FetchProductPrice(widget.id),
                                                          );
                                                    },
                                              icon: isLoading
                                                  ? const SizedBox(
                                                      height: 16,
                                                      width: 16,
                                                      child: CircularProgressIndicator(strokeWidth: 2),
                                                    )
                                                  : const Icon(Icons.refresh),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  )
                                ],
                              ),
                            ),
                            Text(
                              '${getText("Min. order")} ${widget.minOrder} ${getText("pieces")}',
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
                                          backgroundColor:  Colors.yellow.withOpacity(0.9),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              8.0,
                                            ),
                                          ),
                                        ),
                                        onPressed: () async {
                                          // Prefer deeplinkUrl if available, otherwise fall back to AliExpress search by title
                                          Uri? primary;
                                          final link = widget.deeplinkUrl?.trim();
                                          if (link != null && link.isNotEmpty) {
                                            primary = Uri.parse(link);
                                          }

                                          Future<bool> tryLaunch(Uri u) async {
                                            try {
                                              debugPrint('Attempting to launch: $u');
                                              final ok = await launchUrl(u, mode: LaunchMode.externalApplication);
                                              debugPrint('launchUrl returned: $ok');
                                              return ok;
                                            } catch (e) {
                                              debugPrint('launchUrl error for $u -> $e');
                                              return false;
                                            }
                                          }

                                          bool launched = false;
                                          if (primary != null) {
                                            launched = await tryLaunch(primary);
                                          }
                                          if (!launched) {
                                            // Fallback: open AliExpress search by title
                                            final searchQuery = Uri.encodeComponent(widget.title);
                                            final fallback = Uri.parse('https://www.aliexpress.com/wholesale?SearchText=$searchQuery');
                                            launched = await tryLaunch(fallback);
                                          }
                                          if (!launched && mounted) {
                                            showDialog(
                                              context: context,
                                              builder: (ctx) => AlertDialog(
                                                title: Text(getText('Something went wrong')),
                                                content: Text(getText('Could not open the product link. Please try again later.')),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () => Navigator.of(ctx).pop(),
                                                    child: Text(getText('OK')),
                                                  ),
                                                ],
                                              ),
                                            );
                                          }
                                        },
                                        child: Text(
                                          getText('Buy On AliExpress'),
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: isMobile ? 12 : 14,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.white),
                  onPressed: () {
                    context.read<SavedProductBloc>().add(
                      RemoveProductEvent(widget.id),
                    );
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
