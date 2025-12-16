// En tu archivo RouteSelectorWidget.dart

import 'package:app_transportes_unap_estudiantes/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_transportes_unap_estudiantes/students/viewmodels/map_view_model.dart';

class RouteSelectorWidget extends StatelessWidget {
  const RouteSelectorWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<MapViewModel>();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  controller: viewModel.originController,
                  focusNode: viewModel.originFocusNode,
                  onChanged: (query) {
                    viewModel.searchAddresses(query);
                  },
                  onTap: () {
                    if (!viewModel.isSelectorExpanded) {
                      viewModel.toggleSelectorExpansion();
                    }
                  },
                  decoration: InputDecoration(
                    hintText: 'Ingrese origen de viaje',
                    hintStyle: const TextStyle(
                      color: Color.fromARGB(255, 99, 97, 97) 
                    ),
                    prefixIcon: const Icon(Icons.search, color: AppTheme.primaryColor),
                    suffixIcon: viewModel.originController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 20),
                            onPressed: () => viewModel.resetOriginSelection(),
                          )
                        : null,
                    border: InputBorder.none,
                  ),
                ),
              ),
            if (viewModel.isSelectorExpanded)
            _buildExpandedContent(context, viewModel),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandedContent(BuildContext context, MapViewModel viewModel) {
    if (viewModel.isSearching) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: LinearProgressIndicator(
          color: AppTheme.primaryColor,
        ),
      );
    }

    return Column(
      children: [
        const Divider(height: 1),
        
        ListTile(
          leading: const Icon(Icons.my_location, color: AppTheme.primaryColor),
          title: const Text('Usar mi ubicación'),
          onTap: () async {
            if (!context.mounted) return;
            await viewModel.setOriginFromLocation(context); 
          },
        ),
        ListTile(
          leading: const Icon(Icons.location_on, color: AppTheme.primaryColor),
          title: const Text('Seleccionar en el mapa'),
          onTap: () {
            if (!context.mounted) return;

            viewModel.toggleMapSelectionMode();
            viewModel.collapseSelector();
          },
        ),

        if (viewModel.originController.text.isEmpty && viewModel.lastSearchedAddress != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Text(
                  'Recientes',
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.history, color: AppTheme.primaryColor),
                title: Text(viewModel.lastSearchedOrigin!),
                onTap: () async {
                  if (!context.mounted) return;

                  if (viewModel.lastSearchedAddress != null) {

                    await viewModel.setOriginPoint(viewModel.lastSearchedAddress!);
                  }
                },
              ),
            ],
          ),
        if (viewModel.originController.text.isNotEmpty && viewModel.addressSuggestions.isNotEmpty)
          _buildSearchSeparator(),

        if (viewModel.originController.text.isNotEmpty && viewModel.addressSuggestions.isNotEmpty)
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: viewModel.addressSuggestions.length,
            itemBuilder: (context, index) {
              final suggestion = viewModel.addressSuggestions[index];
              return ListTile(
                leading: const Icon(Icons.location_pin, color: Colors.grey),
                title: Text(
                  "${suggestion.placemark.name}, ${suggestion.placemark.locality ?? ''}",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () {
                  viewModel.setOriginFromAddress(suggestion);
                  viewModel.collapseSelector();     
                },
              );
            },
          ),
      ],
    );
  }
  Widget _buildSearchSeparator() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          Expanded(child: Divider()),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              'Resultados de búsqueda',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          Expanded(child: Divider()),
        ],
      ),
    );
  }
}