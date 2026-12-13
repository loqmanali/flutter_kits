# Changelog

## 2.0.0

**BREAKING.** The domain-specific widgets have neutral names and moved from
`presentation/widgets/burger_specific/` to `presentation/widgets/effects/`.
Behaviour is unchanged.

| 1.x | 2.0.0 |
|---|---|
| `BurgerStackAnimation(ingredients: …)` | `StackDropAnimation(children: …)` |
| `IngredientDropAnimation` | `DropInAnimation` |
| `DeliveryRideAnimation(vehicle: …)` | `RideAcrossAnimation(child: …)` |
| `OrderConfetti` | `ConfettiAnimation` |
