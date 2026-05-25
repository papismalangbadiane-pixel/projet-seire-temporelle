# Rapport de Projet : Analyse de Séries Temporelles du S&P 500

## 1. Introduction

Ce projet porte sur l’analyse et la prévision d’une série temporelle représentant les cours de clôture de l’indice boursier S&P 500 entre 1986 et 2018. 
L’objectif principal est d’étudier les propriétés statistiques de la série, de vérifier sa stationnarité, 
puis de construire un modèle de prévision adapté à l’aide des modèles ARIMA et de la méthode de Holt-Winters.

Le projet a été réalisé sous le logiciel R à l’aide de plusieurs bibliothèques spécialisées dans l’analyse des séries temporelles.

---

## 2. Description des données

Les données utilisées proviennent d’un fichier CSV contenant les cours de clôture du S&P 500.

### Variables principales

* `date` : date d’observation
* `close` : cours de clôture de l’indice

Les dates ont été converties au format `Date` dans R afin de faciliter le traitement chronologique.

Le projet vérifie également la présence de valeurs manquantes :

```r
null_values <- is.na(spx500)
num_na_values <- sum(null_values)
```

Aucune valeur manquante n’a été détectée.

---

## 3. Transformation en série temporelle

Les données ont été converties en série chronologique mensuelle grâce à la fonction `ts()` :

```r
pis = ts(spx500$close, frequency = 12,
         start = c(1986, 1),
         end = c(2018, 6))
```

La fréquence mensuelle (`frequency = 12`) permet de représenter les observations sur une base annuelle.

Une visualisation graphique de la série brute montre une forte tendance croissante, indiquant une probable non-stationnarité.

---

## 4. Analyse exploratoire

### 4.1 Visualisation de la série

La série brute a été représentée graphiquement afin d’observer son comportement général.

Les graphiques montrent :

* une tendance croissante importante ;
* une variabilité qui évolue dans le temps ;
* l’absence de saisonnalité clairement visible.

### 4.2 Analyse de l’autocorrélation

Les fonctions d’autocorrélation (ACF) et d’autocorrélation partielle (PACF) ont été utilisées :

```r
acf(dat)
pacf(ds)
```

Les corrélations élevées sur plusieurs retards confirment la présence d’une tendance et donc d’une non-stationnarité.

---

## 5. Tests de stationnarité

Afin de déterminer si la série est stationnaire, plusieurs tests statistiques ont été appliqués.

### Tests utilisés

* Test de Dickey-Fuller augmenté (ADF)
* Test de Phillips-Perron (PP)
* Test KPSS

```r
adf.test(dat)
pp.test(dat)
kpss.test(dat)
```

### Résultats

Les résultats montrent que la série brute n’est pas stationnaire.

Pour corriger ce problème, une différenciation d’ordre 1 a été appliquée :

```r
ds <- diff(dat, lag = 1, differences = 1)
```

Après différenciation, les tests indiquent que la série devient stationnaire.

---

## 6. Modélisation ARIMA

Plusieurs modèles ARIMA ont été estimés afin de trouver le modèle le plus adapté.

### Modèles testés

Les modèles suivants ont été comparés :

* ARIMA(0,1,0)
* ARIMA(1,1,0)
* ARIMA(2,1,0)
* ARIMA(3,1,0)
* ARIMA(4,1,0)
* ARIMA(0,1,1)
* ARIMA(1,1,1)
* ARIMA(2,1,1)
* ARIMA(3,1,1)

### Critère de sélection

Le critère AIC a été utilisé pour sélectionner le meilleur modèle.

```r
arima1$aic
```

Le modèle retenu est celui présentant le plus petit AIC.

---

## 7. Validation du modèle

La validation du modèle a été réalisée à l’aide :

* des tests de Ljung-Box ;
* des tests de Box-Pierce ;
* de l’analyse de l’ACF des résidus ;
* du test de normalité de Shapiro-Wilk.

### Tests sur les résidus

```r
Box.test(arima5$resid, type = "Ljung-Box")
```

Les résidus ne présentent pas d’autocorrélation significative, ce qui indique que le modèle explique correctement la dépendance temporelle.

Le test de Shapiro-Wilk permet d’évaluer la normalité des résidus.

---

## 8. Prévisions

Deux approches de prévision ont été utilisées :

1. Le modèle ARIMA
2. La méthode de Holt-Winters

### 8.1 Prévisions avec ARIMA

Les prévisions ont été réalisées jusqu’en 2024 :

```r
pred <- forecast(arima5, h = 6*per)
```

### 8.2 Prévisions avec Holt-Winters

Deux variantes ont été étudiées :

* Holt-Winters additif
* Holt-Winters multiplicatif

```r
HoltWinters(pis)
HoltWinters(pis, seasonal = "multiplicative")
```

Les résultats ont été comparés graphiquement.

---

## 9. Modèle optimal automatique

La fonction `auto.arima()` a également été utilisée afin d’identifier automatiquement le meilleur modèle ARIMA selon le critère AIC.

```r
arima_opti = auto.arima(pis, ic = 'aic')
```

Cette méthode permet de comparer automatiquement plusieurs configurations possibles.

---

## 10. Conclusion

Ce projet a permis de mettre en pratique les principales techniques d’analyse des séries temporelles sous R.

Les principales étapes réalisées sont :

* nettoyage et préparation des données ;
* transformation en série temporelle ;
* étude de la stationnarité ;
* différenciation de la série ;
* estimation de modèles ARIMA ;
* validation statistique des modèles ;
* réalisation de prévisions ;
* comparaison avec la méthode de Holt-Winters.

Les résultats montrent que les modèles ARIMA constituent une approche efficace pour modéliser l’évolution du S&P 500. La comparaison avec Holt-Winters permet également d’évaluer différentes stratégies de prévision.

---

## 11. Bibliothèques utilisées

Le projet utilise principalement les bibliothèques suivantes :

```r
library(tseries)
library(forecast)
```

Ces bibliothèques permettent d’effectuer les tests de stationnarité, les estimations ARIMA ainsi que les prévisions.

---

## 12. Perspectives

Pour améliorer ce travail, plusieurs pistes peuvent être envisagées :

* intégrer des données plus récentes ;
* comparer avec des modèles SARIMA ;
* utiliser des modèles GARCH pour la volatilité ;
* appliquer des méthodes de machine learning ;
* réaliser une validation croisée des prévisions.

