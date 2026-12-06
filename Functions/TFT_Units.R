tft_units <- function(games, puuid = NULL, trait_table = .Trait_Table_All) {
  
  if (!"units" %in% names(games)) {
    stop("`games` needs a `units` column. Pass the output of Pull_Match_Data().", call. = FALSE)
  }
  
  # One row per unit, keyed by match_id + puuid + slot
  boards <- games |>
    dplyr::select(dplyr::any_of(c("match_id", "game_number", "game_mode", "puuid", "placement")), units)
  
  if (!is.null(puuid)) {
    boards <- dplyr::filter(boards, .data$puuid %in% .env$puuid)
  }
  
  boards <- boards |>
    tidyr::unnest_longer(units, indices_to = "slot") |>
    tidyr::hoist(units, unit_id = "character_id", tier = "tier",
                 rarity = "rarity", items = "itemNames") |>
    dplyr::select(-dplyr::any_of("units"))
  
  # Units, with the champion name from the trait table
  units <- boards |>
    dplyr::left_join(dplyr::select(trait_table, units_character_id, Champion, trait_set),
                     by = c("unit_id" = "units_character_id")) |>
    dplyr::select(dplyr::any_of(c("match_id", "game_number", "game_mode", "puuid", "placement")),
                  slot, unit_id, champion = Champion, tier, rarity, trait_set)
  
  # Items, one row per item
  unit_items <- boards |>
    dplyr::select(match_id, puuid, slot, items) |>
    dplyr::mutate(items = purrr::map(items, ~ as.character(unlist(.x)))) |>
    tidyr::unnest_longer(items, values_to = "item_raw", indices_to = "item_slot") |>
    dplyr::mutate(item = .clean_item_name(item_raw),
                  grants_trait = .emblem_trait(item))
  
  # Traits: native ones from the table, plus any from emblems
  native <- boards |>
    dplyr::select(match_id, puuid, slot, unit_id) |>
    dplyr::inner_join(trait_table, by = c("unit_id" = "units_character_id")) |>
    tidyr::pivot_longer(dplyr::matches("^trait[0-9]+$"),
                        values_to = "trait", values_drop_na = TRUE) |>
    dplyr::transmute(match_id, puuid, slot, trait, source = "native")
  
  emblem <- unit_items |>
    dplyr::filter(!is.na(grants_trait)) |>
    dplyr::transmute(match_id, puuid, slot, trait = grants_trait, source = "emblem")
  
  unknown <- unique(units$unit_id[is.na(units$champion)])
  if (length(unknown) > 0) {
    warning("Not in the trait tables: ", toString(unknown), call. = FALSE)
  }
  
  list(units       = units,
       unit_items  = unit_items,
       unit_traits = dplyr::bind_rows(native, emblem) |> dplyr::distinct())
}






Testing_out_Function <- tft_units(Single_Match_Data, puuid = .tft_cache$user$puuid)

Testing_out_Function$units
Testing_out_Function$unit_items
Testing_out_Function$unit_traits |> dplyr::count(trait, sort = TRUE)

# Every game in Test, all 8 players
Everything <- tft_units(Test)
