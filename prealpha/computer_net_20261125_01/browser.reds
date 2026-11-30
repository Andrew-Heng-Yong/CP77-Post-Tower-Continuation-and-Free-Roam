@wrapMethod(BrowserController)
private final func TryGetWebsiteData(const address: script_ref<String>) -> wref<JournalInternetPage> {
  let page = wrappedMethod(address);
  if !IsDefined(page) || !Equals(Deref(address), "NETdir://ncity.pub") || !IsDefined(this.m_journalManager) {
    return page;
  }
  let news = this.m_journalManager.GetEntryByString("ep1/internet_sites/ep1_home_page/01_nc_news", "gameJournalInternetPage") as JournalInternetPage;
  if page != news {
    return page;
  }
  let state = HousingState.Get(GetGameInstance());
  if !IsDefined(state) || !state.CanShowTowerNetDirectory() {
    return page;
  }
  let directory = this.m_journalManager.GetEntryByString("ep1/internet_sites/ep1_home_page/02_q307", "gameJournalInternetPage") as JournalInternetPage;
  if IsDefined(directory) && Equals(directory.GetAddress(), page.GetAddress()) {
    return directory;
  }
  return page;
}
