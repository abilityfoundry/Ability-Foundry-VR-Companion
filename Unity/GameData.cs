using System;
using System.Collections.Generic;
using Unity.VisualScripting;

[System.Serializable]
public class GameControls
{
    public List<string> Keys;
}

[System.Serializable]
public class GameData
{
    public List<string> Games;
    public List<GameControls> Controls;
    public string CurrentPlaying;
    public List<string> Profiles;
    public string CurrentProfiles;
}