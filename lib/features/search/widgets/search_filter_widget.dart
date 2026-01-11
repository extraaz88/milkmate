import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stackfood_multivendor/features/search/controllers/search_controller.dart' as search;
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:stackfood_multivendor/util/styles.dart';

class SearchFilterWidget extends StatelessWidget {
  const SearchFilterWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<search.SearchController>(builder: (searchController) {
      return Column(
        children: [
          Container(
            height: 45,
            padding: const EdgeInsets.symmetric(
              vertical: Dimensions.paddingSizeExtraSmall,
              horizontal: Dimensions.paddingSizeSmall,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
              border: Border.all(color: Theme.of(context).disabledColor.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                // Sort by dropdown
                Expanded(
                  child: DropdownButton<String>(
                    value: searchController.sortBy.isEmpty ? null : searchController.sortBy,
                    hint: Text('sort_by'.tr, style: robotoRegular),
                    underline: const SizedBox(),
                    onChanged: (value) {
                      searchController.setSortBy(value!);
                      searchController.searchData(searchController.searchText);
                    },
                    items: [
                      DropdownMenuItem(
                        value: 'name_asc',
                        child: Text('name_a_z'.tr, style: robotoRegular),
                      ),
                      DropdownMenuItem(
                        value: 'name_desc',
                        child: Text('name_z_a'.tr, style: robotoRegular),
                      ),
                      DropdownMenuItem(
                        value: 'price_asc',
                        child: Text('price_low_high'.tr, style: robotoRegular),
                      ),
                      DropdownMenuItem(
                        value: 'price_desc',
                        child: Text('price_high_low'.tr, style: robotoRegular),
                      ),
                      DropdownMenuItem(
                        value: 'rating_desc',
                        child: Text('rating'.tr, style: robotoRegular),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(width: Dimensions.paddingSizeSmall),
                
                // Rating filter
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                  ),
                  child: DropdownButton<String>(
                    value: searchController.rating.isEmpty ? null : searchController.rating,
                    hint: Text('rating'.tr, style: robotoRegular),
                    underline: const SizedBox(),
                    onChanged: (value) {
                      searchController.setRating(value!);
                      searchController.searchData(searchController.searchText);
                    },
                    items: [
                      DropdownMenuItem(
                        value: '',
                        child: Text('all'.tr, style: robotoRegular),
                      ),
                      DropdownMenuItem(
                        value: '4+',
                        child: Text('4+'.tr, style: robotoRegular),
                      ),
                      DropdownMenuItem(
                        value: '3+',
                        child: Text('3+'.tr, style: robotoRegular),
                      ),
                      DropdownMenuItem(
                        value: '2+',
                        child: Text('2+'.tr, style: robotoRegular),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: Dimensions.paddingSizeSmall),
          
          // Filter options
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
              border: Border.all(color: Theme.of(context).disabledColor.withOpacity(0.3)),
            ),
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildFilterChip(
                  context,
                  'veg'.tr,
                  searchController.veg,
                  () {
                    searchController.toggleVeg();
                    searchController.searchData(searchController.searchText);
                  },
                ),
                _buildFilterChip(
                  context,
                  'non_veg'.tr,
                  searchController.nonVeg,
                  () {
                    searchController.toggleNonVeg();
                    searchController.searchData(searchController.searchText);
                  },
                ),
                _buildFilterChip(
                  context,
                  'discounted'.tr,
                  searchController.isDiscountedFoods,
                  () {
                    searchController.toggleDiscountedFoods();
                    searchController.searchData(searchController.searchText);
                  },
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _buildFilterChip(BuildContext context, String label, bool isSelected, Function() onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(5),
        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).primaryColor : Theme.of(context).cardColor,
          border: Border.all(color: Theme.of(context).primaryColor),
          borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
        ),
        child: Center(
          child: Text(
            label,
            style: robotoMedium.copyWith(
              color: isSelected ? Theme.of(context).cardColor : Theme.of(context).primaryColor,
              fontSize: Dimensions.fontSizeSmall,
            ),
          ),
        ),
      ),
    );
  }
} 