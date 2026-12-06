# This is a Cache that will store data from functions for later use.

# This is sealed so it will only ever hold what we put in it.

#'[From Username_Info() it stores:]
#'   username = Username,
#'   tagline = Tagline,
#'   region = Region,
#'   puuid = puuid,
#'   region_url = region_url

#' This acts as a failsafe in case the user doesn't store their information in
#' a dataframe. Other functions like Pull_Match_Data will auto pull this data. 
#' Now should I have this? For experienced users no, but 
#' this is targeted at newer users so.... I think its a fine precaution



#'[From Pull_Match_Data() it stores:]

#' Safe_Limit function (one of the helper functions)

#' It saves this because it helps make sure the rate limit isn't going over
#' the specified amount. If the user created a new one every time they would
#' risk going over the rate limit. 

.tft_cache <- new.env(parent = emptyenv())
