import 'package:flutter/material.dart';
import '../../../../core/theme/lab_theme.dart';
class ToolPalette extends StatelessWidget {
 const ToolPalette({super.key,required this.selected,required this.onSelect});final String selected;final ValueChanged<String> onSelect;
 static const tools={'domino':Icons.view_week_rounded,'ball':Icons.circle_outlined,'ramp':Icons.show_chart_rounded,'barrier':Icons.horizontal_rule_rounded,'line':Icons.linear_scale_rounded,'select':Icons.touch_app_outlined,'pan':Icons.pan_tool_outlined};
 @override Widget build(BuildContext context)=>SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:[for(final entry in tools.entries)Padding(padding:const EdgeInsets.only(right:6),child:Semantics(selected:selected==entry.key,button:true,child:Material(color:selected==entry.key?LabTheme.mint:LabTheme.panel,borderRadius:BorderRadius.circular(14),child:InkWell(borderRadius:BorderRadius.circular(14),onTap:()=>onSelect(entry.key),child:SizedBox(width:65,height:65,child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(entry.value,color:selected==entry.key?LabTheme.bg:LabTheme.muted),const SizedBox(height:4),Text(entry.key[0].toUpperCase()+entry.key.substring(1),style:TextStyle(fontSize:11,fontWeight:FontWeight.w600,color:selected==entry.key?LabTheme.bg:Colors.white))]))))))]));
}
