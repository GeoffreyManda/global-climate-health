set -eu
fetch(){ if [ ! -s "$2" ];then curl -fsSL --max-time 150 --retry 2 "$1" -o "$2.part"; mv "$2.part" "$2";fi; }
fetch https://www.insee.fr/fr/statistiques/fichier/6959517/2024-01-26_detail.zip data/deaths_fr.zip
for v in Paris:48.86:2.35 Lyon:45.76:4.84 Marseille:43.30:5.37;do
 city=${v%%:*};loc=${v#*:}
 fetch "https://archive-api.open-meteo.com/v1/archive?latitude=${loc%:*}&longitude=${loc#*:}&start_date=1991-01-01&end_date=2023-12-31&daily=temperature_2m_max&models=era5_land&timezone=Europe%2FParis&elevation=nan" "data/$city.json"
done
