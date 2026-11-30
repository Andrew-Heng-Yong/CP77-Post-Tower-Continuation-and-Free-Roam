public abstract class PTFRAtelierCompatibility {
  @if(ModuleExists("VirtualAtelier.Core") && !ModuleExists("BrowserExtension.System"))
  public static func UsesShopTab() -> Bool {
    return true;
  }

  @if(!ModuleExists("VirtualAtelier.Core") || ModuleExists("BrowserExtension.System"))
  public static func UsesShopTab() -> Bool {
    return false;
  }
}

@if(ModuleExists("VirtualAtelier.Core") && !ModuleExists("BrowserExtension.System"))
@addMethod(WebPage)
public final func PTFRPopulateAtelierPage() -> Bool {
  let body = this.GetWidget(n"page") as inkCompoundWidget;
  if !IsDefined(body) {
    body = this.GetWidget(n"Page") as inkCompoundWidget;
  };
  if !IsDefined(body) {
    body = this.GetRootCompoundWidget();
  };
  if !IsDefined(body) {
    return false;
  };

  body.RemoveAllChildren();
  this.SpawnFromExternal(body, r"base\\gameplay\\gui\\virtual_atelier_stores.inkwidget", n"AtelierStores:VirtualAtelier.UI.AtelierStoresListController");
  return true;
}
