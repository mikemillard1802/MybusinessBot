# Venmo Revenue Framework

## Overview
This framework outlines how our organization can accept Venmo payments, from small business amounts to licensing recurring fees.

## Venmo Business Profile Setup
- No monthly or setup fees
- 1.9% + $0.10 fee for direct/QR payments from Venmo accounts
- 2.29% + $0.09 fee for Tap to Pay contactless payments
- Identity verification required for businesses (SSN/TIN, business name/address/TIN, proof of business existence)
- Weekly limits for verified businesses: $25,000 payment receive limit, $49,999.99/week bank transfer limit
- No limit on total amount received

## Payment Flow
1. Customer pays via Venmo business profile (QR code, direct payment, or Tap to Pay)
2. Payment lands in business Venmo balance
3. Funds can be transferred to bank (free: 1-3 days, instant: 1.75% min $0.25 max $25)
3. Venmo tags payments as purchases, eligible for Purchase Protection Program

## Small Business Amounts (Immediate)
- QR code display at point of service
- Direct Venmo payments (invoice with Venmo link)
- Tap to Pay for in-person card/digital wallet payments
- Example: $100 service → $98.01 received after 1.9% + $0.10 fee

## Licensing Recurring Fees (Structure)
- Venmo is NOT ideal for large recurring licensing fees due to:
  - Weekly receive limits even for verified businesses
  - No built-in subscription/recurring payment framework
  - Better suited for Stripe, Paddle, or similar SaaS platforms
- WORKAROUND: Use Venmo for 'one-off' licensing fee collections, while primary recurring revenue runs through Stripe/PayPal
- hybrid model: Venmo as supplemental/convenience payment; primary platform for subscriptions

## Blocker Tracking
- **Limitation**: Weekly receive limits ($25K verified) may restrict very large single transactions
- **Limitation**: Not designed for automated recurring billing (requires manual collection each cycle)
- **Limitation**: Identity verification required (SSN/TIN for sole props, business docs for entities)
- **Limitation**: Venmo's user agreement prohibits using personal accounts for business; business profile required
- **Mitigation**: Hybrid payment stack (Venmo + Stripe/PayPal); Venmo for small/direct payments; Stripe for subscriptions

## Immediate Action Items
1. Apply for Venmo business profile (linked to existing personal Venmo account)
2. Complete identity verification (SSN/TIN for sole props, business docs for entities)
3. Set up QR code display at point of service
4. Train staff on receiving Venmo payments
5. Document which revenue streams use Venmo vs. primary payment platform
6. Establish weekly reconciliation routine

## Next Phase
Transition to Stripe integration for true recurring licensing fees; use Venmo as complementary direct-payment channel for small invoices and one-off licensing collections.