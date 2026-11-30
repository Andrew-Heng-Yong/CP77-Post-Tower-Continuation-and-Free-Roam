registerForEvent("onInit", function()
  if not PTFRAtelierCompatibility or not PTFRAtelierCompatibility.UsesShopTab() then
    return
  end

  -- Atelier adds this method during REDscript compilation. Bind after it exists.
  Override("WebPage", "PopulateAtelierView", function(page, original)
    if not page:PTFRPopulateAtelierPage() then
      return original()
    end
  end)
end)
