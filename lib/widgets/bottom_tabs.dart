import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class TabItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int badge;
  const TabItem(this.icon, this.activeIcon, this.label, {this.badge = 0});
}

/// Barra inferior: activa = icono navy con indicador lima; inactiva = gris azulado.
class BottomTabs extends StatelessWidget {
  const BottomTabs({super.key, required this.items, required this.index, required this.onTap});
  final List<TabItem> items;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: AppColors.blanco, border: Border(top: BorderSide(color: AppColors.gris))),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: Semantics(
                  selected: i == index,
                  button: true,
                  label: items[i].label,
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Stack(alignment: Alignment.center, children: [
                      if (i == index)
                        Positioned(
                          top: 0,
                          child: Container(
                            width: 28,
                            height: 3,
                            decoration: const BoxDecoration(color: AppColors.lima, borderRadius: BorderRadius.vertical(bottom: Radius.circular(3))),
                          ),
                        ),
                      Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(i == index ? items[i].activeIcon : items[i].icon, color: i == index ? AppColors.navy : AppColors.grisAzul),
                        const SizedBox(height: 4),
                        Text(items[i].label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: i == index ? FontWeight.w600 : FontWeight.w500,
                              color: i == index ? AppColors.navy : AppColors.grisAzul,
                            )),
                      ]),
                      if (items[i].badge > 0)
                        Positioned(
                          top: 8,
                          left: 0,
                          right: 0,
                          child: Align(
                            alignment: const Alignment(0.35, 0),
                            child: Container(
                              constraints: const BoxConstraints(minWidth: 16),
                              height: 16,
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              decoration: BoxDecoration(color: AppColors.lima, borderRadius: BorderRadius.circular(8)),
                              alignment: Alignment.center,
                              child: Text('${items[i].badge}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.navy)),
                            ),
                          ),
                        ),
                    ]),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}
