part of '../screen.dart';

class _AuctionSteps extends StatelessWidget {
  const _AuctionSteps();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _AuctionStep(
          number: 1,
          icon: Icons.verified_user_outlined,
          name: "Get verified",
          explanation: "Sign up and verify your account to start bidding.",
        ),
        SizedBox(height: 10),
        _AuctionStep(
          number: 2,
          icon: Icons.travel_explore_rounded,
          name: "Find your lot",
          explanation: "Browse used, wholesale and refurbished items with video previews.",
        ),
        SizedBox(height: 10),
        _AuctionStep(
          number: 3,
          icon: Icons.gavel_rounded,
          name: "Place your bid",
          explanation: "Bid live. Your payment is protected by escrow when you win.",
        ),
      ],
    );
  }
}
