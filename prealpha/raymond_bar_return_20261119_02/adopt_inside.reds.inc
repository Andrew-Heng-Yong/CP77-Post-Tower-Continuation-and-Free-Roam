    // An older save can already be waiting for the exit with V inside.
    if this.Own(5, "Finished") == 0 && this.Fact("mq040_active") == 1 &&
       this.Fact("PTFRS29_mq040_biosculpt_BarPresence") == 0 {
      let game = this.GetGameInstance();
      let content = GameInstance.GetQuestsContentSystem(game);
      let qs = GameInstance.GetQuestsSystem(game);
      if IsDefined(qs) && IsDefined(content) && content.IsTokensActivationBlockedBySource(n"mq040_bar") {
        qs.SetFactStr("PTFRS29_mq040_biosculpt_BarPresence", 1);
      }
    }
