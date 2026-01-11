# How to Use Dairy Animation Widgets

This guide shows you how to use the custom dairy-themed animation widgets in your MilkMate app.

## Import the Widgets

```dart
import 'package:stackfood_multivendor/common/widgets/dairy_animations_widget.dart';
```

---

## 1. Dairy Floating Particles

**Use Case**: Background decoration, splash screens, loading states

```dart
Stack(
  children: [
    // Your content here
    Text("Hello"),
    
    // Add floating particles
    DairyFloatingParticles(
      particleCount: 20,
      particleColor: Colors.blue.withOpacity(0.3),
    ),
  ],
)
```

**Properties**:
- `particleCount`: Number of particles (default: 20)
- `particleColor`: Color of particles (default: white with opacity)

---

## 2. Milk Wave Animation

**Use Case**: Loading screens, decorative backgrounds

```dart
MilkWaveAnimation(
  waveColor: Theme.of(context).primaryColor,
  child: Container(
    height: 200,
    child: Center(
      child: Text("Loading..."),
    ),
  ),
)
```

**Properties**:
- `child`: Widget to display
- `waveColor`: Color of the wave effect

---

## 3. Animated Slide Card

**Use Case**: List items, product cards, menu items

```dart
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) {
    return AnimatedSlideCard(
      index: index,
      child: ProductCard(product: items[index]),
    );
  },
)
```

**Properties**:
- `child`: Widget to animate
- `index`: Index for staggered animation (default: 0)

**Features**:
- Automatically staggers animation based on index
- Slides in from right with fade effect
- 100ms delay per index

---

## 4. Pulsing Dairy Icon

**Use Case**: Notifications, badges, attention indicators

```dart
PulsingDairyIcon(
  icon: Icons.local_drink,
  color: Theme.of(context).primaryColor,
  size: 32,
)
```

**Properties**:
- `icon`: Icon to display
- `color`: Icon color
- `size`: Icon size (default: 24)

**Use Examples**:
```dart
// In app bar
AppBar(
  actions: [
    PulsingDairyIcon(
      icon: Icons.notifications,
      color: Colors.white,
    ),
  ],
)

// As a feature highlight
Card(
  child: Column(
    children: [
      PulsingDairyIcon(
        icon: Icons.local_offer,
        color: Colors.orange,
        size: 48,
      ),
      Text("Special Offer!"),
    ],
  ),
)
```

---

## 5. Dairy Shimmer Effect

**Use Case**: Loading placeholders, skeleton screens

```dart
// Loading state
isLoading 
  ? DairyShimmerEffect(
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    )
  : ActualContent()
```

**Properties**:
- `child`: Widget to apply shimmer effect to

**Best Practices**:
```dart
// Product list loading
ListView.builder(
  itemCount: isLoading ? 5 : products.length,
  itemBuilder: (context, index) {
    if (isLoading) {
      return DairyShimmerEffect(
        child: ProductCardSkeleton(),
      );
    }
    return ProductCard(product: products[index]);
  },
)
```

---

## 6. Bouncing Milk Icon

**Use Case**: Welcome screens, empty states, decorative elements

```dart
// Empty cart screen
Center(
  child: Column(
    children: [
      BouncingMilkIcon(
        icon: Icons.shopping_cart_outlined,
        color: Theme.of(context).primaryColor,
        size: 64,
      ),
      SizedBox(height: 16),
      Text("Your cart is empty"),
    ],
  ),
)
```

**Properties**:
- `icon`: Icon to bounce
- `color`: Icon color
- `size`: Icon size (default: 40)

**Use Cases**:
- Empty states
- Success messages
- Welcome screens
- Feature highlights

---

## Complete Example: Animated Product Card

Here's a complete example combining multiple animations:

```dart
class AnimatedProductCard extends StatelessWidget {
  final Product product;
  final int index;
  
  const AnimatedProductCard({
    Key? key,
    required this.product,
    required this.index,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedSlideCard(
      index: index,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          children: [
            // Product image
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                product.image,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            
            // Offer badge with pulsing icon
            if (product.hasOffer)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      PulsingDairyIcon(
                        icon: Icons.local_offer,
                        color: Colors.white,
                        size: 16,
                      ),
                      SizedBox(width: 4),
                      Text(
                        "OFFER",
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
```

---

## Animation Best Practices

### 1. **Don't Overdo It**
- Use animations purposefully
- Keep durations reasonable (300-1000ms)
- Avoid too many simultaneous animations

### 2. **Performance**
- Always dispose AnimationControllers
- Use `const` constructors where possible
- Avoid animating large lists without optimization

### 3. **Accessibility**
- Consider users with motion sensitivity
- Provide option to reduce motion (future enhancement)
- Keep animations smooth and predictable

### 4. **Testing**
- Test on different devices
- Check performance on low-end devices
- Verify animations work in both themes

---

## Quick Tips

### Make Any Widget Fade In:
```dart
TweenAnimationBuilder<double>(
  tween: Tween(begin: 0.0, end: 1.0),
  duration: const Duration(milliseconds: 500),
  builder: (context, value, child) {
    return Opacity(
      opacity: value,
      child: YourWidget(),
    );
  },
)
```

### Make Any Widget Slide In:
```dart
TweenAnimationBuilder<Offset>(
  tween: Tween(begin: Offset(0, 0.2), end: Offset.zero),
  duration: const Duration(milliseconds: 500),
  builder: (context, value, child) {
    return Transform.translate(
      offset: value,
      child: YourWidget(),
    );
  },
)
```

### Make Any Widget Scale:
```dart
TweenAnimationBuilder<double>(
  tween: Tween(begin: 0.8, end: 1.0),
  duration: const Duration(milliseconds: 500),
  curve: Curves.elasticOut,
  builder: (context, value, child) {
    return Transform.scale(
      scale: value,
      child: YourWidget(),
    );
  },
)
```

---

## Troubleshooting

### Animation Not Playing?
1. Check if widget is mounted: `if (mounted) { ... }`
2. Verify AnimationController is initialized in `initState()`
3. Ensure controller is disposed in `dispose()`

### Jerky Animation?
1. Reduce particle count
2. Use simpler curves
3. Check for heavy widgets being animated

### Animation Too Fast/Slow?
1. Adjust duration in AnimationController
2. Modify animation curves
3. Change delay timings

---

**Happy Animating! 🥛✨**

