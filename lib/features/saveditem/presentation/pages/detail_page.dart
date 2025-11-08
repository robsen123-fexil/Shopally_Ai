import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopallymobile/core/localization/localization_store.dart';
import 'package:shopallymobile/features/saveditem/presentation/widgets/savedpagewidget/rating.dart';
import 'package:url_launcher/url_launcher.dart';

class DetailPage extends StatefulWidget {
  const DetailPage({super.key, required this.item});

  final dynamic item;

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  int _currentImageIndex = 0;
  String _preferredCurrency = 'USD'; // 'USD' or 'BIRR'

  @override
  void initState() {
    super.initState();
    _loadPreferredCurrency();
  }

  Future<void> _loadPreferredCurrency() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString('CACHED_USER');
      if (jsonString != null) {
        final map = jsonDecode(jsonString) as Map<String, dynamic>;
        final cur = (map['currency'] as String?)?.toUpperCase();
        if (cur == 'BIRR' || cur == 'USD') {
          if (mounted) {
            setState(() => _preferredCurrency = cur!);
          }
        }
      }
    } catch (_) {
      // ignore errors; fallback to USD
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<String> _images = [
      // Replace with your other image assets
      widget.item.imageUrl,
      widget.item.imageUrl,
      widget.item.imageUrl,
    ];
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300.0,
            pinned: true,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            elevation: 0,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  PageView.builder(
                    itemCount: _images.length,
                    onPageChanged: (index) {
                      setState(() => _currentImageIndex = index);
                    },
                    itemBuilder: (context, index) {
                      return Image.network(
                        _images[index],
                        fit: BoxFit.cover,
                      );
                    },
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black26,
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_images.length, (index) {
                        final bool isActive = _currentImageIndex == index;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          height: 8,
                          width: isActive ? 18 : 8,
                          decoration: BoxDecoration(
                            color: isActive
                                ? Colors.white
                                : Colors.white.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.item.productName,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const RatingBar(rating: 3.8, size: 20),
                  const SizedBox(height: 20),
                  Text(
                    getText('description'),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.item.productDescription,
                    style: TextStyle(
                      fontSize: 16,
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  
                  // Price card
                 
                    
                  
                  const SizedBox(height: 20),
                  // Details
                  Text(
                    getText('Details'),
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Additional details from widget.item
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Rating and AI Match
                      Row(
                        children: [
                          Icon(Icons.star, color: Colors.amber.shade600, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            'Rating: ${widget.item.productRating.toStringAsFixed(1)}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Theme.of(context).textTheme.bodyMedium?.color,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Icon(Icons.auto_awesome, color: Theme.of(context).colorScheme.primary, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            'AI Match: ${(widget.item.aiMatchPercentage ).toStringAsFixed(0)}%',
                            style: TextStyle(
                              fontSize: 14,
                              color: Theme.of(context).textTheme.bodyMedium?.color,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Seller score and stock
                      Row(
                        children: [
                          const Icon(Icons.verified_user, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            'Seller score: ${widget.item.sellerScore.toStringAsFixed(1)}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Theme.of(context).textTheme.bodyMedium?.color,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Icon(
                            widget.item.inStock ? Icons.check_circle : Icons.cancel,
                            color: widget.item.inStock ? Colors.green : Colors.red,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            widget.item.inStock ? 'In Stock' : 'Out of Stock',
                            style: TextStyle(
                              fontSize: 14,
                              color: Theme.of(context).textTheme.bodyMedium?.color,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Sold and delivery
                      Row(
                        children: [

                          if (widget.item.deliveryEstimate != "")
                          
                          Row(
                            children: [

                          const Icon(Icons.local_shipping, size: 18),
                          const SizedBox(width: 6),
  
                              Text(
                                
                              
                                'Delivery: ${widget.item.deliveryEstimate}', 
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Theme.of(context).textTheme.bodyMedium?.color,
                                ),
                              ),
                            ],
                          ),
                          
                          const Icon(Icons.shopping_bag, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            'Sold: ${widget.item.numberSold}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Theme.of(context).textTheme.bodyMedium?.color,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Tax and Discount
                      Row(
                        children: [
                          const Icon(Icons.receipt_long, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            'Tax: ${widget.item.taxRate.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Theme.of(context).textTheme.bodyMedium?.color,
                            ),
                          ),
                          const SizedBox(width: 16),
                          const Icon(Icons.local_offer, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            'Discount: ${widget.item.discount.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Theme.of(context).textTheme.bodyMedium?.color,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // FX Timestamp
                      if (widget.item.fxTimestamp != null)
                        Row(
                          children: [
                            const Icon(Icons.access_time, size: 18),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'FX Timestamp: ${widget.item.fxTimestamp.toIso8601String()}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Theme.of(context).textTheme.bodyMedium?.color,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 12),
                      // Deeplink URL (as plain text)
                      if (widget.item.deeplinkUrl != null && widget.item.deeplinkUrl.toString().isNotEmpty)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                         
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final raw = widget.item.deeplinkUrl.toString();
                                  final uri = Uri.tryParse(raw);
                                  if (uri == null) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(getText('Invalid link'))),
                                    );
                                    return;
                                  }
                                  final ok = await launchUrl(
                                    uri,
                                    mode: LaunchMode.externalApplication,
                                  );
                                  if (!ok && mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(getText('Could not open link'))),
                                    );
                                  }
                                },
                                icon: const Icon(Icons.open_in_new),
                                label: Text(getText('Open link' , ) , style:TextStyle(color: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium?.color, )),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                ),
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 20),
                      // Summary bullets
                      if (widget.item.summaryBullets != null && widget.item.summaryBullets.isNotEmpty) ...[
                        Text(
                          getText('Key Features'),
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: List.generate(widget.item.summaryBullets.length, (i) {
                            final bullet = widget.item.summaryBullets[i].toString();
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.check_circle, size: 18, color: Colors.green),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      bullet,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Theme.of(context).textTheme.bodyMedium?.color,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            border: Border(
              top: BorderSide(color: Theme.of(context).dividerColor.withOpacity(0.3)),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      getText('Price'),
                      style: TextStyle(
                        fontSize: 20,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _preferredCurrency == 'BIRR'
                          ? (widget.item.priceEtb > 0
                                ? 'ETB ${widget.item.priceEtb.toStringAsFixed(2)}'
                                : 'ETB ${(widget.item.priceUsd * 160).toStringAsFixed(2)}')
                          : 'USD ${widget.item.priceUsd.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: (widget.item.deeplinkUrl != null && widget.item.deeplinkUrl.toString().isNotEmpty)
                    ? () async {
                        await Clipboard.setData(ClipboardData(text: widget.item.deeplinkUrl.toString()));
                       
                      }
                    : null,
                icon:  Icon(Icons.copy , color:Theme.of(context).textTheme.bodyMedium?.color,
                ),
                label: Text(getText('Copy link') , style:TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color,
                  )),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
