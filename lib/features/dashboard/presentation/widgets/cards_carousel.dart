import 'package:bank_app/features/accounts/domain/entities/account.dart';
import 'package:bank_app/features/accounts/domain/entities/bank_card.dart';
import 'package:bank_app/features/dashboard/presentation/widgets/account_summary_card.dart';
import 'package:bank_app/features/dashboard/presentation/widgets/credit_card.dart';
import 'package:bank_app/theme/app_colors.dart';
import 'package:flutter/material.dart';

class CardsCarousel extends StatefulWidget {
  const CardsCarousel({
    super.key,
    required this.c,
    required this.userName,
    required this.accounts,
    required this.cards,
    this.onProductChanged,
  });

  final AppColors c;
  final String userName;
  final List<Account> accounts;
  final List<BankCard> cards;

  /// Se llama con el número de la tarjeta o cuenta que queda visible.
  final ValueChanged<String>? onProductChanged;

  @override
  State<CardsCarousel> createState() => _CardsCarouselState();
}

class _CardsCarouselState extends State<CardsCarousel> {
  final PageController _controller = PageController(viewportFraction: 0.92);
  int _currentIndex = 0;

  List<_CarouselProduct> get _items {
    final items = <_CarouselProduct>[];

    for (final card in widget.cards) {
      items.add(_CarouselProduct.card(card: card));
    }

    for (final account in widget.accounts) {
      items.add(_CarouselProduct.account(account));
    }

    return items;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;

    if (items.isEmpty) {
      return CreditCard(
        c: widget.c,
        userName: widget.userName,
        cardNumber: '0000 0000 0000 0000',
        expiryDate: '--/--',
        productLabel: 'Sin productos',
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 210,
          child: PageView.builder(
            controller: _controller,
            itemCount: items.length,
            onPageChanged: (index) {
              if (_currentIndex == index) return;
              setState(() {
                _currentIndex = index;
              });
              widget.onProductChanged?.call(
                items[index].when(
                  card: (card) => card.cardNumber,
                  account: (account) => account.accountNumber,
                ),
              );
            },
            itemBuilder: (context, index) {
              final item = items[index];
              final isActive = index == _currentIndex;

              return AnimatedScale(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                scale: isActive ? 1 : 0.94,
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: item.when(
                    card: (card) => CreditCard(
                      c: widget.c,
                      userName: card.cardHolderName.isNotEmpty
                          ? card.cardHolderName
                          : widget.userName,
                      cardNumber: card.cardNumber,
                      expiryDate: card.expirationDate,
                      productLabel: 'Tarjeta',
                    ),
                    account: (account) => AccountSummaryCard(
                      c: widget.c,
                      userName: widget.userName,
                      account: account,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(items.length, (index) {
            final isActive = _currentIndex == index;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: isActive ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: isActive
                    ? widget.c.primary
                    : widget.c.textMuted.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(999),
              ),
            );
          }),
        ),
      ],
    );
  }
}

sealed class _CarouselProduct {
  const _CarouselProduct();

  const factory _CarouselProduct.card({required BankCard card}) =
      _CarouselCardProduct;

  const factory _CarouselProduct.account(Account account) =
      _CarouselAccountProduct;

  T when<T>({
    required T Function(BankCard card) card,
    required T Function(Account account) account,
  }) {
    final product = this;
    if (product is _CarouselCardProduct) {
      return card(product.card);
    }
    if (product is _CarouselAccountProduct) {
      return account(product.account);
    }
    throw StateError('Unknown carousel product type');
  }
}

class _CarouselCardProduct extends _CarouselProduct {
  const _CarouselCardProduct({required this.card});

  final BankCard card;
}

class _CarouselAccountProduct extends _CarouselProduct {
  const _CarouselAccountProduct(this.account);

  final Account account;
}

// ignore: unused_element
